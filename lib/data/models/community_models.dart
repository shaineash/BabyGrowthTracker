import 'package:cloud_firestore/cloud_firestore.dart';

const communityFlairs = ['Pregnancy', 'Newborn', 'Toddler', 'Nutrition', 'Dads', 'Tips'];

DateTime _time(dynamic v) => v is Timestamp ? v.toDate() : DateTime.now();

List<String> _strings(dynamic v) => v is List ? v.map((e) => e.toString()).toList() : <String>[];

/// Community post — Firestore `posts/{postId}`.
class Post {
  Post({
    required this.id,
    required this.authorId,
    required this.author,
    required this.role,
    required this.createdAt,
    required this.flair,
    required this.title,
    required this.body,
    required this.heartedBy,
    required this.commentCount,
  });

  final String id;
  final String authorId;
  final String author; // "Juan D."
  final String role; // "Mom" or "Dad"
  final DateTime createdAt;
  final String flair;
  final String title;
  final String body;
  final List<String> heartedBy;
  final int commentCount;

  int get hearts => heartedBy.length;
  bool heartedByUser(String uid) => heartedBy.contains(uid);

  factory Post.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return Post(
      id: doc.id,
      authorId: (m['authorId'] as String?) ?? '',
      author: (m['author'] as String?) ?? 'Parent',
      role: (m['role'] as String?) ?? 'Mom',
      createdAt: _time(m['createdAt']),
      flair: (m['flair'] as String?) ?? 'Tips',
      title: (m['title'] as String?) ?? '',
      body: (m['body'] as String?) ?? '',
      heartedBy: _strings(m['heartedBy']),
      commentCount: (m['commentCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Comment or reply — Firestore `posts/{postId}/comments/{commentId}`.
/// A reply has [parentId] set to the comment it answers.
class Comment {
  Comment({
    required this.id,
    required this.parentId,
    required this.authorId,
    required this.author,
    required this.role,
    required this.createdAt,
    required this.text,
    required this.heartedBy,
    required this.deleted,
  });

  final String id;
  final String? parentId;
  final String authorId;
  final String author;
  final String role;
  final DateTime createdAt;
  final String text;
  final List<String> heartedBy;
  final bool deleted;

  /// Filled in on the client when the thread is built.
  final List<Comment> replies = [];

  int get hearts => heartedBy.length;
  bool heartedByUser(String uid) => heartedBy.contains(uid);

  factory Comment.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return Comment(
      id: doc.id,
      parentId: m['parentId'] as String?,
      authorId: (m['authorId'] as String?) ?? '',
      author: (m['author'] as String?) ?? 'Parent',
      role: (m['role'] as String?) ?? 'Mom',
      createdAt: _time(m['createdAt']),
      text: (m['text'] as String?) ?? '',
      heartedBy: _strings(m['heartedBy']),
      deleted: (m['deleted'] as bool?) ?? false,
    );
  }
}

/// A Parent Community notification for the post/comment author —
/// Firestore `users/{uid}/notifications/{id}`.
///
/// type: "heart" (post hearted), "heartComment" (comment hearted),
/// "comment" (new comment on your post) or "reply" (reply to your comment).
class CommunityNotification {
  CommunityNotification({
    required this.id,
    required this.type,
    required this.postId,
    required this.fromUid,
    required this.fromName,
    required this.fromRole,
    required this.snippet,
    required this.createdAt,
    required this.read,
  });

  final String id;
  final String type;
  final String postId;
  final String fromUid;
  final String fromName;
  final String fromRole;
  final String snippet;
  final DateTime createdAt;
  final bool read;

  /// e.g. "Ana S. (Mom) commented on your post"
  String get message {
    final who = '$fromName ($fromRole)';
    switch (type) {
      case 'heart':
        return '$who reacted ♥ to your post';
      case 'heartComment':
        return '$who reacted ♥ to your comment';
      case 'reply':
        return '$who replied to your comment';
      case 'comment':
      default:
        return '$who commented on your post';
    }
  }

  factory CommunityNotification.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? {};
    return CommunityNotification(
      id: doc.id,
      type: (m['type'] as String?) ?? 'comment',
      postId: (m['postId'] as String?) ?? '',
      fromUid: (m['fromUid'] as String?) ?? '',
      fromName: (m['fromName'] as String?) ?? 'A parent',
      fromRole: (m['fromRole'] as String?) ?? 'Mom',
      snippet: (m['snippet'] as String?) ?? '',
      createdAt: _time(m['createdAt']),
      read: (m['read'] as bool?) ?? false,
    );
  }
}