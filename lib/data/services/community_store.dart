import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/community_models.dart';

/// Parent Community backed by Firestore.
///
///   posts/{postId}                      → title, body, flair, author, heartedBy[], commentCount
///   posts/{postId}/comments/{commentId} → text, parentId (null = top-level), heartedBy[], deleted
///   users/{uid}/notifications/{id}       → reactions, comments and replies on that user's posts
///
/// Every user sees the same feed in real time.
class CommunityStore extends ChangeNotifier {
  CommunityStore({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  String? _listeningUid;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _notifSub;
  String _myName = 'A parent';
  String _myRole = 'Mom';

  List<CommunityNotification> _notifications = [];
  List<CommunityNotification> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.read).length;

  List<Post> _posts = [];
  List<Post> get posts => _posts;
  bool loading = false;
  String? error;

  CollectionReference<Map<String, dynamic>> get _postsRef => _db.collection('posts');
  CollectionReference<Map<String, dynamic>> _commentsRef(String postId) =>
      _postsRef.doc(postId).collection('comments');

  /// Starts listening to the newest 200 posts of ALL parents (Mom and Dad
  /// accounts). Called when the Community opens. If a different account is
  /// now logged in, or the last connection failed, it reconnects.
  void listen(String uid, {String? name, String? role}) {
    if (name != null && name.isNotEmpty) _myName = name;
    if (role != null && role.isNotEmpty) _myRole = role;
    if (_sub != null && _listeningUid == uid && error == null) return;
    _sub?.cancel();
    _listenNotifications(uid);
    _listeningUid = uid;
    loading = true;
    error = null;
    notifyListeners();
    _sub = _postsRef.orderBy('createdAt', descending: true).limit(200).snapshots().listen(
      (snap) {
        _posts = snap.docs.map(Post.fromDoc).toList();
        loading = false;
        error = null;
        notifyListeners();
      },
      onError: (Object e) {
        loading = false;
        error = 'Could not load posts. Check your internet connection, then tap Retry.';
        debugPrint('Community error: $e');
        // Allow listen() to start again (e.g. from the Retry button).
        _sub = null;
        notifyListeners();
      },
    );
  }

  /// Stops listening (called on log out).
  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    await _notifSub?.cancel();
    _notifSub = null;
    _notifications = [];
    _listeningUid = null;
    _posts = [];
    notifyListeners();
  }

  // ================================================================ Notifications

  CollectionReference<Map<String, dynamic>> _notifRef(String uid) =>
      _db.collection('users').doc(uid).collection('notifications');

  /// Live list of the reactions, comments and replies on MY posts/comments.
  void _listenNotifications(String uid) {
    _notifSub?.cancel();
    _notifications = [];
    if (uid.isEmpty) return;
    _notifSub = _notifRef(uid).orderBy('createdAt', descending: true).limit(50).snapshots().listen(
      (snap) {
        _notifications = snap.docs.map(CommunityNotification.fromDoc).toList();
        notifyListeners();
      },
      onError: (Object e) => debugPrint('Community notifications error: $e'),
    );
  }

  String _snippet(String text) {
    final t = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    return t.length > 80 ? '${t.substring(0, 77)}…' : t;
  }

  /// Sends a notification to [toUid] (never to yourself). A fixed [docId]
  /// (used for hearts) means hearting again doesn't create duplicates.
  Future<void> _notify({
    required String toUid,
    required String fromUid,
    required String type,
    required String postId,
    required String snippet,
    String? docId,
  }) async {
    if (toUid.isEmpty || toUid == fromUid) return;
    final ref = docId == null ? _notifRef(toUid).doc() : _notifRef(toUid).doc(docId);
    try {
      await ref.set({
        'type': type,
        'postId': postId,
        'fromUid': fromUid,
        'fromName': _myName,
        'fromRole': _myRole,
        'snippet': _snippet(snippet),
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // A failed notification must never block the post/comment itself.
      debugPrint('Could not send notification: $e');
    }
  }

  Future<void> _unnotify(String toUid, String fromUid, String docId) async {
    if (toUid.isEmpty || toUid == fromUid) return;
    try {
      await _notifRef(toUid).doc(docId).delete();
    } catch (_) {}
  }

  Future<void> markNotificationRead(String uid, String id) =>
      _notifRef(uid).doc(id).update({'read': true});

  Future<void> markAllNotificationsRead(String uid) async {
    final batch = _db.batch();
    for (final n in _notifications.where((n) => !n.read)) {
      batch.update(_notifRef(uid).doc(n.id), {'read': true});
    }
    await batch.commit();
  }

  /// Deletes all of a user's notifications (used when the profile is deleted).
  Future<void> clearNotifications(String uid) async {
    final snap = await _notifRef(uid).get();
    final batch = _db.batch();
    for (final d in snap.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
  }

  Post? byId(String id) {
    for (final p in _posts) {
      if (p.id == id) return p;
    }
    return null;
  }

  // ================================================================ Posts

  Future<String> addPost({
    required String uid,
    required String author,
    required String role,
    required String flair,
    String title = '',
    required String body,
  }) async {
    final ref = await _postsRef.add({
      'authorId': uid,
      'author': author,
      'role': role,
      'flair': flair,
      'title': title.trim(),
      'body': body.trim(),
      'heartedBy': <String>[],
      'commentCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// Deletes a post and all of its comments.
  Future<void> deletePost(String postId) async {
    final comments = await _commentsRef(postId).get();
    final batch = _db.batch();
    for (final c in comments.docs) {
      batch.delete(c.reference);
    }
    batch.delete(_postsRef.doc(postId));
    await batch.commit();
  }

  Future<void> toggleHeartPost(Post post, String uid) async {
    final hearting = !post.heartedByUser(uid);
    await _postsRef.doc(post.id).update({
      'heartedBy': hearting ? FieldValue.arrayUnion([uid]) : FieldValue.arrayRemove([uid]),
    });
    final docId = 'heart_${post.id}_$uid';
    if (hearting) {
      await _notify(
          toUid: post.authorId, fromUid: uid, type: 'heart', postId: post.id, snippet: post.title.isNotEmpty ? post.title : post.body, docId: docId);
    } else {
      await _unnotify(post.authorId, uid, docId);
    }
  }

  // ================================================================ Comments

  /// Live list of a post's comments, arranged into a reply tree.
  Stream<List<Comment>> thread(String postId) {
    return _commentsRef(postId).orderBy('createdAt').snapshots().map((snap) {
      final all = snap.docs.map(Comment.fromDoc).toList();
      final byId = {for (final c in all) c.id: c};
      final roots = <Comment>[];
      for (final c in all) {
        final parent = c.parentId == null ? null : byId[c.parentId];
        if (parent == null) {
          roots.add(c);
        } else {
          parent.replies.add(c);
        }
      }
      return roots;
    });
  }

  /// Adds a comment ([parentId] null) or a reply.
  Future<void> addComment({
    required String postId,
    String? parentId,
    required String uid,
    required String author,
    required String role,
    required String text,
  }) async {
    final batch = _db.batch();
    final ref = _commentsRef(postId).doc();
    batch.set(ref, {
      'parentId': parentId,
      'authorId': uid,
      'author': author,
      'role': role,
      'text': text.trim(),
      'heartedBy': <String>[],
      'deleted': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(_postsRef.doc(postId), {'commentCount': FieldValue.increment(1)});
    // Remember the comment on the user's profile, so it can be removed if the
    // profile is deleted.
    batch.set(_db.collection('users').doc(uid), {
      'myComments': FieldValue.arrayUnion(['$postId/${ref.id}']),
    }, SetOptions(merge: true));
    await batch.commit();

    // Notify the post author (comment) and, for a reply, the comment author.
    var postAuthor = byId(postId)?.authorId;
    if (postAuthor == null) {
      final p = await _postsRef.doc(postId).get();
      postAuthor = (p.data()?['authorId'] as String?) ?? '';
    }
    String parentAuthor = '';
    if (parentId != null) {
      final parent = await _commentsRef(postId).doc(parentId).get();
      parentAuthor = (parent.data()?['authorId'] as String?) ?? '';
      await _notify(toUid: parentAuthor, fromUid: uid, type: 'reply', postId: postId, snippet: text);
    }
    if (postAuthor != parentAuthor) {
      await _notify(toUid: postAuthor, fromUid: uid, type: 'comment', postId: postId, snippet: text);
    }
  }

  /// Used when a profile is deleted: removes the user's posts (with their
  /// comments) and marks the user's comments on other posts as deleted.
  Future<void> removeUserContent(String uid, List<String> myComments) async {
    final mine = await _postsRef.where('authorId', isEqualTo: uid).get();
    for (final p in mine.docs) {
      await deletePost(p.id);
    }
    for (final path in myComments) {
      final parts = path.split('/');
      if (parts.length != 2) continue;
      try {
        await _commentsRef(parts[0]).doc(parts[1]).update({'deleted': true, 'text': '', 'heartedBy': <String>[]});
      } catch (_) {
        // The post or comment may already be gone.
      }
    }
  }

  Future<void> toggleHeartComment(String postId, Comment c, String uid) async {
    final hearting = !c.heartedByUser(uid);
    await _commentsRef(postId).doc(c.id).update({
      'heartedBy': hearting ? FieldValue.arrayUnion([uid]) : FieldValue.arrayRemove([uid]),
    });
    final docId = 'heartc_${c.id}_$uid';
    if (hearting) {
      await _notify(toUid: c.authorId, fromUid: uid, type: 'heartComment', postId: postId, snippet: c.text, docId: docId);
    } else {
      await _unnotify(c.authorId, uid, docId);
    }
  }

  /// Deletes a comment/reply. If others replied to it, it stays as
  /// "[deleted]" so their replies are still readable (like Reddit).
  /// [parent] is the comment this one replies to (if any).
  Future<void> deleteComment(String postId, Comment c, {Comment? parent}) async {
    final batch = _db.batch();
    final ref = _commentsRef(postId).doc(c.id);
    if (c.replies.isNotEmpty) {
      batch.update(ref, {'deleted': true, 'text': '', 'heartedBy': <String>[]});
    } else {
      batch.delete(ref);
      // Clean up a "[deleted]" parent that has no replies left.
      if (parent != null && parent.deleted && parent.replies.length == 1) {
        batch.delete(_commentsRef(postId).doc(parent.id));
      }
    }
    batch.update(_postsRef.doc(postId), {'commentCount': FieldValue.increment(-1)});
    await batch.commit();
  }

  // ================================================================ Helpers

  /// Flattens the comment tree with depth (and parent) for indented display.
  static List<(Comment, int, Comment?)> flatten(List<Comment> list, [int depth = 0, Comment? parent]) {
    final out = <(Comment, int, Comment?)>[];
    for (final c in list) {
      out.add((c, depth, parent));
      out.addAll(flatten(c.replies, depth + 1, c));
    }
    return out;
  }

  @override
  void dispose() {
    _sub?.cancel();
    _notifSub?.cancel();
    super.dispose();
  }
}