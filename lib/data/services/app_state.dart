import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../core/utils/date_helpers.dart';
import '../../core/utils/validators.dart';
import '../models/content_models.dart';
import '../models/family_link.dart';
import '../models/prep_models.dart';
import '../sample/checklist_data.dart';
import '../models/user_profile.dart';

/// Signed-in user + everything they save (checklists, bookmarks, settings).
///
/// Firebase Auth handles the account. The profile and saved progress live in
/// one Firestore document per user: `users/{uid}`.
class AppState extends ChangeNotifier {
  AppState({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  UserProfile? _user;
  UserProfile? get user => _user;
  bool get isLoggedIn => _user != null;

  DocumentReference<Map<String, dynamic>> _doc(String uid) => _db.collection('users').doc(uid);

  /// Shared family document, keyed by the Mother's email (lower-case).
  DocumentReference<Map<String, dynamic>> _familyDoc(String email) =>
      _db.collection('families').doc(email.trim().toLowerCase());

  // ================================================================ Auth

  /// Called by the splash screen: restores the last logged-in session.
  Future<void> restoreSession() async {
    final current = _auth.currentUser;
    if (current == null) return;
    try {
      await _load(current.uid, fallbackEmail: current.email ?? '');
    } catch (_) {
      // Offline or deleted profile: ask the user to log in again.
      _user = null;
    }
  }

  Future<void> signUp({
    required String firstName,
    required String middleName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim().toLowerCase(), password: password);
    final uid = cred.user!.uid;
    _resetLocal();
    _user = UserProfile(
      uid: uid,
      firstName: Validators.capitalizeName(firstName),
      middleName: Validators.capitalizeName(middleName),
      lastName: Validators.capitalizeName(lastName),
      email: email.trim().toLowerCase(),
    );
    await cred.user!.updateDisplayName(_user!.fullName);
    await _doc(uid).set({
      ..._user!.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    notifyListeners();
  }

  /// Logs in to an EXISTING account only. Firebase never creates an account
  /// here; and if the login has no Baby Growth Tracker profile (e.g. it was
  /// deleted), the login is refused instead of making a new profile.
  Future<void> logIn({required String email, required String password}) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email.trim().toLowerCase(), password: password);
    final snap = await _doc(cred.user!.uid).get();
    if (!snap.exists) {
      // Remove the leftover login so the email can be used to sign up again.
      try {
        await cred.user!.delete();
      } catch (_) {
        await _auth.signOut();
      }
      throw FirebaseAuthException(code: 'no-profile');
    }
    await _load(cred.user!.uid, fallbackEmail: email.trim());
  }

  Future<void> sendPasswordReset(String email) => _auth.sendPasswordResetEmail(email: email.trim());

  /// Confirms the current password (Firebase asks for a recent login
  /// before changing the password or deleting the account).
  Future<User> _reauthenticate(String currentPassword) async {
    final current = _auth.currentUser;
    if (current == null || current.email == null) {
      throw FirebaseAuthException(code: 'requires-recent-login');
    }
    final cred = EmailAuthProvider.credential(email: current.email!, password: currentPassword);
    await current.reauthenticateWithCredential(cred);
    return current;
  }

  /// Changes the password directly in the app.
  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    final current = await _reauthenticate(currentPassword);
    await current.updatePassword(newPassword);
  }

  /// Permanently deletes the account: posts and comments, the family link,
  /// the profile document and the login. [removeContent] deletes the user's
  /// community posts/comments (passed in from CommunityStore).
  Future<void> deleteAccount({
    required String password,
    required Future<void> Function(String uid, List<String> myComments) removeContent,
    Future<void> Function(String uid)? clearNotifications,
  }) async {
    final u = _user;
    if (u == null) return;
    final current = await _reauthenticate(password);
    _saveTimer?.cancel();

    // 1. Community posts and comments.
    final snap = await _doc(u.uid).get();
    final myComments = ((snap.data()?['myComments'] as List?) ?? const []).map((e) => e.toString()).toList();
    try {
      await removeContent(u.uid, myComments);
    } catch (e) {
      debugPrint('Could not remove all community content: $e');
    }

    // 2. Family link.
    await _familySub?.cancel();
    _familySub = null;
    _family = null;
    try {
      if (u.role == ParentRole.mother && u.email.isNotEmpty) {
        await _familyDoc(u.email).delete();
      } else if (u.role == ParentRole.father && u.linkedMotherEmail.isNotEmpty) {
        await _familyDoc(u.linkedMotherEmail).set({
          'fathers': {u.uid: FieldValue.delete()},
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Could not remove family link: $e');
    }

    // Community notifications stored under the profile.
    if (clearNotifications != null) {
      try {
        await clearNotifications(u.uid);
      } catch (e) {
        debugPrint('Could not clear notifications: $e');
      }
    }

    // 3. Profile, then 4. the login itself.
    await _doc(u.uid).delete();
    await current.delete();
    _user = null;
    _resetLocal();
    notifyListeners();
  }

  Future<void> logOut() async {
    _saveTimer?.cancel();
    await _flushSave();
    await _familySub?.cancel();
    _familySub = null;
    _family = null;
    await _auth.signOut();
    _user = null;
    _resetLocal();
    notifyListeners();
  }

  Future<void> _load(String uid, {required String fallbackEmail}) async {
    final snap = await _doc(uid).get();
    final data = snap.data();
    _resetLocal();
    if (data == null) {
      // No profile for this login: never create one automatically.
      await _auth.signOut();
      _user = null;
      notifyListeners();
      throw FirebaseAuthException(code: 'no-profile');
    }
    _user = UserProfile.fromMap(uid, data);
    _readProgress(data);
    notifyListeners();
    if (_user?.role == ParentRole.mother) unawaited(_syncFamily());
    _listenFamily();
  }

  // ================================================================ Role & setup

  Future<void> setRole(ParentRole role) async {
    final u = _user;
    if (u == null) return;
    u.role = role;
    notifyListeners();
    await _doc(u.uid).set({'role': role.name}, SetOptions(merge: true));
  }

  Future<void> saveSetup({
    required String displayName,
    String partnerName = '',
    required bool isPregnant,
    int? pregnancyWeek,
    DateTime? dueDate,
    DateTime? lmp,
    String babyName = '',
    DateTime? babyBirthDate,
    String? photo,
  }) async {
    final u = _user;
    if (u == null) return;
    if (photo != null) u.photo = photo;
    u.displayName = Validators.capitalizeName(displayName);
    u.partnerName = Validators.capitalizeName(partnerName);
    u.isPregnant = isPregnant;
    u.setupComplete = true;
    u.babyName = babyName.trim();
    if (babyBirthDate != null || !isPregnant) u.babyBirthDate = babyBirthDate ?? u.babyBirthDate;

    if (lmp != null) u.lmp = lmp;
    if (isPregnant) {
      int week;
      if (pregnancyWeek != null) {
        week = pregnancyWeek.clamp(1, 40);
      } else if (dueDate != null) {
        week = DateHelpers.weekFromDueDate(dueDate);
      } else if (lmp != null) {
        week = DateHelpers.weekFromLmp(lmp);
      } else {
        week = u.pregnancyWeek ?? 20;
      }
      u.pregnancyWeek = week;
      u.dueDate = dueDate ?? DateHelpers.dueDateFromWeek(week);
    }
    notifyListeners();
    await _doc(u.uid).set(u.toMap(), SetOptions(merge: true));
    if (u.role == ParentRole.mother) {
      await _syncFamily();
      _listenFamily();
    }
  }

  // ================================================================ Mother ↔ Father link

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _familySub;
  Map<String, dynamic>? _family;

  /// Father: true when linked to a Mother account.
  bool get isLinkedToMother =>
      _user?.role == ParentRole.father && (_user?.linkedMotherEmail.isNotEmpty ?? false);

  /// Mother: names of the fathers linked to her account.
  List<String> get linkedFatherNames {
    final f = (_family?['fathers'] as Map?)?.cast<String, dynamic>() ?? {};
    return f.values.map((v) => v.toString()).where((v) => v.isNotEmpty).toList();
  }

  /// Father: Mom's "Today's Maternal Care" progress as (done, total), or null.
  (int, int)? get momCareToday {
    if (!isLinkedToMother || _family == null) return null;
    final total = (_family!['careTotal'] as num?)?.toInt() ?? 5;
    final done = _family!['careDate'] == _today ? (_family!['careDone'] as num?)?.toInt() ?? 0 : 0;
    return (done, total);
  }

  /// Finds the Mother's account by email and checks her full name.
  Future<FamilyLink> findMother({required String email, required String motherName}) async {
    final key = email.trim().toLowerCase();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(key)) {
      throw LinkException('Enter Mom\'s email address.');
    }
    if (key == _user?.email.trim().toLowerCase()) {
      throw LinkException('That is your own email. Enter Mom\'s email.');
    }
    final snap = await _familyDoc(key).get();
    final data = snap.data();
    if (data == null) {
      throw LinkException(
          'No Mom account found with that email. Ask her to sign up as Mother and finish her setup first.');
    }
    final realName = (data['motherName'] as String?) ?? '';
    if (!_sameName(realName, motherName)) {
      throw LinkException('The name doesn\'t match the Mom account with that email. Check her full name.');
    }
    return FamilyLink.fromMap(key, data);
  }

  /// Links this Father to the Mother: copies her pregnancy/baby details
  /// and keeps them updated live.
  Future<void> linkToMother(FamilyLink link) async {
    final u = _user;
    if (u == null) return;
    u.linkedMotherEmail = link.motherEmail;
    u.partnerName = link.motherName;
    u.isPregnant = link.isPregnant;
    u.pregnancyWeek = link.pregnancyWeek;
    u.dueDate = link.dueDate;
    u.babyBirthDate = link.babyBirthDate;
    if (link.babyName.isNotEmpty) u.babyName = link.babyName;
    notifyListeners();
    await _doc(u.uid).set(u.toMap(), SetOptions(merge: true));
    // Lets Mom see who is linked to her (only the "fathers" field can be changed by Dad).
    await _familyDoc(link.motherEmail).set({
      'fathers': {u.uid: u.fullName},
    }, SetOptions(merge: true));
    _listenFamily();
  }

  /// Removes the link (Father side).
  Future<void> unlinkMother() async {
    final u = _user;
    if (u == null || u.linkedMotherEmail.isEmpty) return;
    final email = u.linkedMotherEmail;
    await _familySub?.cancel();
    _familySub = null;
    _family = null;
    u.linkedMotherEmail = '';
    notifyListeners();
    await _doc(u.uid).set({'linkedMotherEmail': ''}, SetOptions(merge: true));
    try {
      await _familyDoc(email).set({
        'fathers': {u.uid: FieldValue.delete()},
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Could not remove link on Mom\'s side: $e');
    }
  }

  /// Mother: writes the shared family info that a linked Father reads.
  Future<void> _syncFamily() async {
    final u = _user;
    if (u == null || u.role != ParentRole.mother || u.email.isEmpty) return;
    Timestamp? ts(DateTime? d) => d == null ? null : Timestamp.fromDate(d);
    final careDone = _checks.entries.where((e) => e.key.startsWith('momcare-') && e.value).length;
    try {
      await _familyDoc(u.email).set({
        'motherUid': u.uid,
        'motherName': u.fullName,
        'motherEmail': u.email.trim().toLowerCase(),
        'isPregnant': u.isPregnant,
        'pregnancyWeek': u.pregnancyWeek,
        'dueDate': ts(u.dueDate),
        'babyName': u.babyName,
        'babyBirthDate': ts(u.babyBirthDate),
        'careDone': careDone,
        'careTotal': 5,
        'careDate': _today,
        'healthConditions': u.healthConditions,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Could not update family info: $e');
    }
  }

  /// Mother: listens to see linked fathers. Father: listens to Mom's updates.
  void _listenFamily() {
    final u = _user;
    if (u == null) return;
    var key = '';
    if (u.role == ParentRole.mother) {
      key = u.email;
    } else if (u.role == ParentRole.father) {
      key = u.linkedMotherEmail;
    }
    if (key.isEmpty) return;
    final email = key;
    _familySub?.cancel();
    _familySub = _familyDoc(email).snapshots().listen(
      (snap) {
        final data = snap.data();
        _family = data;
        final me = _user;
        if (me != null && me.role == ParentRole.father && data != null) {
          final link = FamilyLink.fromMap(email, data);
          if (link.motherName.isNotEmpty) me.partnerName = link.motherName;
          me.isPregnant = link.isPregnant;
          me.pregnancyWeek = link.pregnancyWeek ?? me.pregnancyWeek;
          me.dueDate = link.dueDate ?? me.dueDate;
          me.babyBirthDate = link.babyBirthDate;
          if (link.babyName.isNotEmpty) me.babyName = link.babyName;
          me.healthConditions = ((data['healthConditions'] as List?) ?? const []).map((e) => e.toString()).toList();
        }
        notifyListeners();
      },
      onError: (Object e) => debugPrint('Family link error: $e'),
    );
  }

  /// "Ana Santos Reyes" matches "ana reyes" (same first and last name).
  static bool _sameName(String a, String b) {
    List<String> words(String s) => s.toLowerCase().trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final x = words(a), y = words(b);
    if (x.isEmpty || y.isEmpty) return false;
    if (x.join(' ') == y.join(' ')) return true;
    return x.first == y.first && x.last == y.last;
  }

  // ================================================================ Pregnancy & baby

  int get pregnancyWeek => _user?.pregnancyWeek ?? 20;

  DateTime get dueDate => _user?.dueDate ?? DateHelpers.dueDateFromWeek(pregnancyWeek);

  /// Moving the week slider updates the screen instantly and saves shortly after.
  void setPregnancyWeek(int week) {
    final u = _user;
    if (u == null) return;
    u.pregnancyWeek = week.clamp(1, 40);
    notifyListeners();
    _scheduleSave();
  }

  String get babyName {
    final n = _user?.babyName ?? '';
    if (n.isNotEmpty) return n;
    final last = _user?.lastName ?? '';
    return last.isEmpty ? 'Baby' : 'Baby $last';
  }

  Future<void> setBabyName(String name) async {
    final u = _user;
    if (u == null) return;
    u.babyName = name.trim();
    notifyListeners();
    await _doc(u.uid).set({'babyName': u.babyName}, SetOptions(merge: true));
    if (u.role == ParentRole.mother) await _syncFamily();
  }

  /// Mother's health conditions (used to filter Healthy Lifestyle advice).
  List<String> get healthConditions => _user?.healthConditions ?? const [];

  Future<void> setHealthConditions(List<String> conditions) async {
    final u = _user;
    if (u == null) return;
    u.healthConditions = [...conditions];
    notifyListeners();
    await _doc(u.uid).set({'healthConditions': u.healthConditions}, SetOptions(merge: true));
    if (u.role == ParentRole.mother) await _syncFamily();
  }

  // ================================================================ Saved progress

  /// Checklist items whose keys start with these prefixes reset every day.
  static const _dailyPrefixes = ['momcare-', 'dad-'];

  final Map<String, bool> _checks = {};
  final Set<String> _bookmarks = {};
  final Set<String> _readArticles = {};
  final Set<String> _favorites = {};
  final Set<String> _learned = {};
  final Set<String> _addedTasks = {};
  final Set<String> _readNotifications = {};
  final Map<String, bool> _notificationSettings = {};
  final List<String> customDailyTasks = [];
  final List<String> customPrepItems = []; // old format, migrated into prepGroups
  final List<PrepGroup> prepGroups = [];
  bool dailyReminderOn = true;

  /// Daily reminder time as "HH:mm" (24-hour).
  String reminderTime = '20:00';

  /// Reminders the parent created (none are added automatically).
  final List<Reminder> reminders = [];

  /// Child's weight/height records (newest last).
  final List<GrowthEntry> growthEntries = [];

  /// 'boy', 'girl' or '' (needed for the growth reference values).
  String babySex = '';

  void _resetLocal() {
    _checks.clear();
    _bookmarks.clear();
    _readArticles.clear();
    _favorites.clear();
    _learned.clear();
    _addedTasks.clear();
    _readNotifications.clear();
    _notificationSettings.clear();
    customDailyTasks.clear();
    customPrepItems.clear();
    prepGroups
      ..clear()
      ..addAll(_defaultPrepGroups());
    dailyReminderOn = true;
    reminderTime = '20:00';
    reminders.clear();
    growthEntries.clear();
    babySex = '';
  }

  static List<PrepGroup> _defaultPrepGroups() => [
        for (var c = 0; c < babyPrepCategories.length; c++)
          PrepGroup(
            id: 'c$c',
            title: babyPrepCategories[c].title,
            items: [
              for (var i = 0; i < babyPrepCategories[c].items.length; i++)
                PrepItem(id: 'c${c}i$i', text: babyPrepCategories[c].items[i]),
            ],
          ),
      ];

  String get _today {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  void _readProgress(Map<String, dynamic> data) {
    final p = (data['progress'] as Map?)?.cast<String, dynamic>() ?? {};
    Set<String> set(String k) => ((p[k] as List?) ?? const []).map((e) => e.toString()).toSet();
    List<String> list(String k) => ((p[k] as List?) ?? const []).map((e) => e.toString()).toList();

    final checks = (p['checks'] as Map?)?.cast<String, dynamic>() ?? {};
    checks.forEach((k, v) => _checks[k] = v == true);
    // New day → clear the daily checklists.
    if (p['checksDate'] != _today) {
      _checks.removeWhere((k, _) => _dailyPrefixes.any(k.startsWith));
    }
    _bookmarks.addAll(set('bookmarks'));
    _readArticles.addAll(set('readArticles'));
    _favorites.addAll(set('favorites'));
    _learned.addAll(set('learned'));
    _addedTasks.addAll(set('addedTasks'));
    _readNotifications.addAll(set('readNotifications'));
    customDailyTasks.addAll(list('customDailyTasks'));
    customPrepItems.addAll(list('customPrepItems'));
    final ns = (p['notificationSettings'] as Map?)?.cast<String, dynamic>() ?? {};
    ns.forEach((k, v) => _notificationSettings[k] = v == true);
    dailyReminderOn = (p['dailyReminderOn'] as bool?) ?? true;
    reminderTime = (p['reminderTime'] as String?) ?? '20:00';
    reminders.addAll(((p['reminders'] as List?) ?? const [])
        .whereType<Map>()
        .map((m) => Reminder.fromMap(m.cast<String, dynamic>()))
        .whereType<Reminder>());
    growthEntries.addAll(((p['growth'] as List?) ?? const [])
        .whereType<Map>()
        .map((m) => GrowthEntry.fromMap(m.cast<String, dynamic>()))
        .whereType<GrowthEntry>());
    growthEntries.sort((a, b) => a.date.compareTo(b.date));
    babySex = (p['babySex'] as String?) ?? '';

    final groups = (p['prepGroups'] as List?)?.whereType<Map>().toList();
    if (groups != null) {
      prepGroups
        ..clear()
        ..addAll(groups.map((g) => PrepGroup.fromMap(g.cast<String, dynamic>())));
    } else {
      // Older saves: keep ticks from "prep{c}-{i}" and custom items "prepx-{i}".
      for (var c = 0; c < babyPrepCategories.length; c++) {
        for (var i = 0; i < babyPrepCategories[c].items.length; i++) {
          if (_checks.remove('prep$c-$i') == true) _checks['prep-c${c}i$i'] = true;
        }
      }
      if (customPrepItems.isNotEmpty) {
        prepGroups.add(PrepGroup(id: 'gx', title: 'My Items', items: [
          for (var i = 0; i < customPrepItems.length; i++) PrepItem(id: 'x$i', text: customPrepItems[i]),
        ]));
        for (var i = 0; i < customPrepItems.length; i++) {
          if (_checks.remove('prepx-$i') == true) _checks['prep-x$i'] = true;
        }
        customPrepItems.clear();
      }
    }
  }

  Map<String, dynamic> _progressMap() => {
        'checks': _checks,
        'checksDate': _today,
        'bookmarks': _bookmarks.toList(),
        'readArticles': _readArticles.toList(),
        'favorites': _favorites.toList(),
        'learned': _learned.toList(),
        'addedTasks': _addedTasks.toList(),
        'readNotifications': _readNotifications.toList(),
        'notificationSettings': _notificationSettings,
        'customDailyTasks': customDailyTasks,
        'prepGroups': prepGroups.map((g) => g.toMap()).toList(),
        'dailyReminderOn': dailyReminderOn,
        'reminderTime': reminderTime,
        'reminders': reminders.map((r) => r.toMap()).toList(),
        'growth': growthEntries.map((g) => g.toMap()).toList(),
        'babySex': babySex,
      };

  Timer? _saveTimer;

  /// Saves progress about 1 second after the last change (fewer writes).
  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 1), _flushSave);
  }

  Future<void> _flushSave() async {
    final u = _user;
    if (u == null) return;
    try {
      await _doc(u.uid).set({
        'progress': _progressMap(),
        'pregnancyWeek': u.pregnancyWeek,
        'dueDate': u.dueDate == null ? null : Timestamp.fromDate(u.dueDate!),
      }, SetOptions(merge: true));
      if (u.role == ParentRole.mother) await _syncFamily();
    } catch (e) {
      debugPrint('Could not save progress: $e');
    }
  }

  void _changed() {
    notifyListeners();
    _scheduleSave();
  }

  // ---- checklists
  bool isChecked(String key) => _checks[key] ?? false;

  void toggleCheck(String key) {
    _checks[key] = !isChecked(key);
    _changed();
  }

  /// Count checked items for keys "prefix-0" .. "prefix-(count-1)".
  int checkedCount(String prefix, int count) {
    var n = 0;
    for (var i = 0; i < count; i++) {
      if (isChecked('$prefix-$i')) n++;
    }
    return n;
  }

  void resetChecks(String prefix) {
    _checks.removeWhere((k, _) => k.startsWith('$prefix-'));
    _changed();
  }

  // ---- baby preparation checklist (editable)
  String _newId() => DateTime.now().microsecondsSinceEpoch.toRadixString(36);

  bool isPrepChecked(PrepItem item) => isChecked('prep-${item.id}');
  void togglePrep(PrepItem item) => toggleCheck('prep-${item.id}');

  /// (total, done) across all preparation items.
  (int, int) get prepProgress {
    var total = 0, done = 0;
    for (final g in prepGroups) {
      for (final i in g.items) {
        total++;
        if (isPrepChecked(i)) done++;
      }
    }
    return (total, done);
  }

  void addPrepItem(PrepGroup group, String text) {
    if (text.trim().isEmpty) return;
    group.items.add(PrepItem(id: _newId(), text: text.trim()));
    _changed();
  }

  void editPrepItem(PrepItem item, String text) {
    if (text.trim().isEmpty) return;
    item.text = text.trim();
    _changed();
  }

  void removePrepItem(PrepGroup group, PrepItem item) {
    group.items.remove(item);
    _checks.remove('prep-${item.id}');
    _changed();
  }

  void addPrepGroup(String title) {
    if (title.trim().isEmpty) return;
    prepGroups.add(PrepGroup(id: 'g${_newId()}', title: title.trim(), items: []));
    _changed();
  }

  void renamePrepGroup(PrepGroup group, String title) {
    if (title.trim().isEmpty) return;
    group.title = title.trim();
    _changed();
  }

  void removePrepGroup(PrepGroup group) {
    for (final i in group.items) {
      _checks.remove('prep-${i.id}');
    }
    prepGroups.remove(group);
    _changed();
  }

  void resetPrepToDefault() {
    _checks.removeWhere((k, _) => k.startsWith('prep-'));
    prepGroups
      ..clear()
      ..addAll(_defaultPrepGroups());
    _changed();
  }

  // ---- reminders created by the parent
  /// Upcoming reminders (from today on), soonest first.
  List<Reminder> get upcomingReminders {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final list = reminders.where((r) => !r.date.isBefore(start)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  void addReminder({required String title, required DateTime date, String note = '', String category = ''}) {
    if (title.trim().isEmpty) return;
    final h = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final time = '$h:${date.minute.toString().padLeft(2, '0')} ${date.hour < 12 ? 'AM' : 'PM'}';
    reminders.add(Reminder(
      id: _newId(),
      title: title.trim(),
      date: date,
      detail: note.trim().isEmpty ? time : '$time · ${note.trim()}',
      category: category,
    ));
    _changed();
  }

  void removeReminder(Reminder r) {
    reminders.removeWhere((x) => x.id == r.id);
    _changed();
  }

  // ---- child growth records
  void addGrowthEntry({required DateTime date, required double weightKg, required double heightCm}) {
    growthEntries.add(GrowthEntry(id: _newId(), date: date, weightKg: weightKg, heightCm: heightCm));
    growthEntries.sort((a, b) => a.date.compareTo(b.date));
    _changed();
  }

  void removeGrowthEntry(GrowthEntry e) {
    growthEntries.removeWhere((x) => x.id == e.id);
    _changed();
  }

  void setBabySex(String sex) {
    babySex = sex;
    _changed();
  }

  /// Child's age in whole months (0 if no birth date).
  int get babyAgeMonths {
    final b = _user?.babyBirthDate;
    if (b == null) return 0;
    final n = DateTime.now();
    var m = (n.year - b.year) * 12 + n.month - b.month;
    if (n.day < b.day) m--;
    return m < 0 ? 0 : m;
  }

  // ---- daily reminder (saved and shown; no phone notification)
  void toggleDailyReminder() {
    dailyReminderOn = !dailyReminderOn;
    _changed();
  }

  void setReminderTime(int hour, int minute) {
    reminderTime = '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    dailyReminderOn = true;
    _changed();
  }

  (int, int) get reminderHourMinute {
    final parts = reminderTime.split(':');
    final h = int.tryParse(parts.first) ?? 20;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return (h.clamp(0, 23), m.clamp(0, 59));
  }

  /// e.g. "8:00 PM"
  String get reminderTimeLabel {
    final (h, m) = reminderHourMinute;
    final hour12 = h % 12 == 0 ? 12 : h % 12;
    return '$hour12:${m.toString().padLeft(2, '0')} ${h < 12 ? 'AM' : 'PM'}';
  }

  /// Saves right away (used by "Save Progress" buttons).
  Future<void> saveNow() async {
    _saveTimer?.cancel();
    await _flushSave();
  }

  // ---- articles
  bool isBookmarked(String id) => _bookmarks.contains(id);
  bool isRead(String id) => _readArticles.contains(id);
  bool isFavorite(String id) => _favorites.contains(id);
  bool isLearned(String id) => _learned.contains(id);
  bool isAddedToTasks(String id) => _addedTasks.contains(id);

  void toggleBookmark(String id) => _toggle(_bookmarks, id);
  void toggleRead(String id) => _toggle(_readArticles, id);
  void toggleFavorite(String id) => _toggle(_favorites, id);
  void toggleLearned(String id) => _toggle(_learned, id);

  void addToTasks(String id, String task) {
    if (_addedTasks.contains(id) || task.isEmpty) return;
    _addedTasks.add(id);
    customDailyTasks.add(task);
    _changed();
  }

  int learnedCount(Iterable<String> ids) => ids.where(_learned.contains).length;

  void _toggle(Set<String> set, String id) {
    if (!set.remove(id)) set.add(id);
    _changed();
  }

  // ---- notifications
  bool isNotificationRead(String id) => _readNotifications.contains(id);

  void markNotificationRead(String id) {
    _readNotifications.add(id);
    _changed();
  }

  void markAllRead(Iterable<String> ids) {
    _readNotifications.addAll(ids);
    _changed();
  }

  bool notificationSetting(String key) => _notificationSettings[key] ?? true;

  void toggleNotificationSetting(String key) {
    _notificationSettings[key] = !notificationSetting(key);
    _changed();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _familySub?.cancel();
    super.dispose();
  }
}