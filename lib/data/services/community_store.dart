import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/community_models.dart';

/// Parent Community backed by Firestore.
///
///   posts/{postId}                      → title, body, flair, author, heartedBy[], commentCount
///   posts/{postId}/comments/{commentId} → text, parentId (null = top-level), heartedBy[], deleted
///
/// Every user sees the same feed in real time.
class CommunityStore extends ChangeNotifier {
  CommunityStore({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  String? _listeningUid;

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
  void listen(String uid) {
    if (_sub != null && _listeningUid == uid && error == null) return;
    _sub?.cancel();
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
    _listeningUid = null;
    _posts = [];
    notifyListeners();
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

  Future<void> toggleHeartPost(Post post, String uid) {
    return _postsRef.doc(post.id).update({
      'heartedBy': post.heartedByUser(uid) ? FieldValue.arrayRemove([uid]) : FieldValue.arrayUnion([uid]),
    });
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

  Future<void> toggleHeartComment(String postId, Comment c, String uid) {
    return _commentsRef(postId).doc(c.id).update({
      'heartedBy': c.heartedByUser(uid) ? FieldValue.arrayRemove([uid]) : FieldValue.arrayUnion([uid]),
    });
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
    super.dispose();
  }
}