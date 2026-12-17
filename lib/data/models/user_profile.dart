import 'package:cloud_firestore/cloud_firestore.dart';

enum ParentRole { mother, father }

/// The signed-in parent and their family details.
/// Stored in Firestore at `users/{uid}`.
class UserProfile {
  UserProfile({
    required this.uid,
    required this.firstName,
    this.middleName = '',
    required this.lastName,
    required this.email,
    this.role,
    this.displayName = '',
    this.partnerName = '',
    this.linkedMotherEmail = '',
    this.babyName = '',
    this.isPregnant = true,
    this.pregnancyWeek,
    this.dueDate,
    this.lmp,
    this.babyBirthDate,
    this.photo = '',
    this.setupComplete = false,
    List<String>? healthConditions,
  }) : healthConditions = healthConditions ?? [];

  final String uid;
  String firstName;
  String middleName;
  String lastName;
  String email;
  ParentRole? role;

  /// Name typed on the setup screen (overrides the sign-up name when set).
  String displayName;
  String partnerName;

  /// Father only: email of the Mother account he is linked to ('' = not linked).
  String linkedMotherEmail;
  String babyName;
  bool isPregnant;
  int? pregnancyWeek;
  DateTime? dueDate;

  /// Mother: first day of the last menstrual period.
  DateTime? lmp;
  DateTime? babyBirthDate;

  /// Profile photo as a small base64 JPEG ('' = no photo).
  String photo;

  /// True once the required setup ("personalize your journey") is saved.
  bool setupComplete;

  /// Mother: health conditions chosen in Healthy Lifestyle (e.g. 'anemia').
  List<String> healthConditions;

  /// "Juan Santos Dela Cruz"
  String get fullName {
    if (displayName.trim().isNotEmpty) return displayName.trim();
    return [firstName, middleName, lastName].where((s) => s.trim().isNotEmpty).map((s) => s.trim()).join(' ');
  }

  /// "Juan"
  String get greetingName {
    final parts = fullName.split(' ');
    return parts.isEmpty ? '' : parts.first;
  }

  /// "Juan D." — used in the Community.
  String get shortName {
    final parts = fullName.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'Parent';
    if (parts.length == 1) return parts.first;
    return '${parts.first} ${parts.last[0].toUpperCase()}.';
  }

  String get initial => fullName.isEmpty ? '?' : fullName[0].toUpperCase();

  String get roleLabel => role == ParentRole.father ? 'Dad' : 'Mom';

  // ---------------------------------------------------------------- Firestore

  Map<String, dynamic> toMap() => {
        'firstName': firstName,
        'middleName': middleName,
        'lastName': lastName,
        'email': email,
        'role': role?.name,
        'displayName': displayName,
        'partnerName': partnerName,
        'linkedMotherEmail': linkedMotherEmail,
        'babyName': babyName,
        'isPregnant': isPregnant,
        'pregnancyWeek': pregnancyWeek,
        'dueDate': dueDate == null ? null : Timestamp.fromDate(dueDate!),
        'lmp': lmp == null ? null : Timestamp.fromDate(lmp!),
        'babyBirthDate': babyBirthDate == null ? null : Timestamp.fromDate(babyBirthDate!),
        'setupComplete': setupComplete,
        'photo': photo,
        'healthConditions': healthConditions,
      };

  factory UserProfile.fromMap(String uid, Map<String, dynamic> m) {
    DateTime? date(dynamic v) => v is Timestamp ? v.toDate() : null;
    final roleName = m['role'] as String?;
    return UserProfile(
      uid: uid,
      firstName: (m['firstName'] as String?) ?? '',
      middleName: (m['middleName'] as String?) ?? '',
      lastName: (m['lastName'] as String?) ?? '',
      email: (m['email'] as String?) ?? '',
      role: roleName == 'mother' ? ParentRole.mother : (roleName == 'father' ? ParentRole.father : null),
      displayName: (m['displayName'] as String?) ?? '',
      partnerName: (m['partnerName'] as String?) ?? '',
      linkedMotherEmail: (m['linkedMotherEmail'] as String?) ?? '',
      babyName: (m['babyName'] as String?) ?? '',
      isPregnant: (m['isPregnant'] as bool?) ?? true,
      pregnancyWeek: (m['pregnancyWeek'] as num?)?.toInt(),
      dueDate: date(m['dueDate']),
      lmp: date(m['lmp']),
      babyBirthDate: date(m['babyBirthDate']),
      setupComplete: (m['setupComplete'] as bool?) ??
          (m['role'] != null && (m['pregnancyWeek'] != null || m['babyBirthDate'] != null)),
      photo: (m['photo'] as String?) ?? '',
      healthConditions: ((m['healthConditions'] as List?) ?? const []).map((e) => e.toString()).toList(),
    );
  }
}