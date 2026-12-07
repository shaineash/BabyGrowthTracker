import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_helpers.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/community_models.dart';
import '../../../data/services/app_state.dart';
import '../../../data/services/auth_errors.dart';
import '../../../data/services/community_store.dart';
import 'community_widgets.dart';

/// One post with its live comments and replies.
class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({super.key, required this.postId, this.justPosted = false});

  final String postId;
  final bool justPosted;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _comment = TextEditingController();
  final _reply = TextEditingController();
  String? _replyingTo; // comment id
  late final Stream<List<Comment>> _thread;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _thread = context.read<CommunityStore>().thread(widget.postId);
  }

  @override
  void dispose() {
    _comment.dispose();
    _reply.dispose();
    super.dispose();
  }

  void _error(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyAuthError(e))));
  }

  Future<void> _send({String? parentId, required TextEditingController controller}) async {
    final me = context.read<AppState>().user;
    final text = controller.text.trim();
    if (me == null || text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await context.read<CommunityStore>().addComment(
            postId: widget.postId,
            parentId: parentId,
            uid: me.uid,
            author: me.shortName,
            role: me.roleLabel,
            text: text,
          );
      controller.clear();
      if (mounted) {
        FocusScope.of(context).unfocus();
        setState(() => _replyingTo = null);
      }
    } catch (e) {
      _error(e);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CommunityStore>();
    final me = context.watch<AppState>().user;
    final uid = me?.uid ?? '';
    final post = store.byId(widget.postId);

    if (post == null) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BackCircleButton(),
                const Spacer(),
                Center(
                  child: store.loading
                      ? const CircularProgressIndicator()
                      : const Text('This post is no longer available.'),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  BackCircleButton(),
                  SizedBox(width: 10),
                  Text('Post', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Expanded(
              child: StreamBuilder<List<Comment>>(
                stream: _thread,
                builder: (context, snap) {
                  final thread = CommunityStore.flatten(snap.data ?? const []);
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    children: [
                      if (widget.justPosted)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration:
                              BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(12)),
                          child: const Text('Your post is live! Other parents can now see it.',
                              style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w800)),
                        ),
                      AuthorLine(
                        author: post.author,
                        role: post.role,
                        time: DateHelpers.timeAgo(post.createdAt),
                        trailing: FlairChip(post.flair),
                      ),
                      if (post.title.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(post.title,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, height: 1.3)),
                      ],
                      if (post.body.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(post.body, style: const TextStyle(fontSize: 16, height: 1.6)),
                      ],
                      const SizedBox(height: 8),
                      const Divider(color: Color(0xFFF0EBF5)),
                      Row(
                        children: [
                          HeartButton(
                            hearted: post.heartedByUser(uid),
                            count: post.hearts,
                            onTap: () => store.toggleHeartPost(post, uid).catchError(_error),
                          ),
                          SmallAction(
                            icon: Icons.chat_bubble_outline_rounded,
                            label: '${post.commentCount} comments',
                            onTap: () {},
                          ),
                          const Spacer(),
                          if (post.authorId == uid)
                            SmallAction(
                              icon: Icons.delete_outline_rounded,
                              label: 'Delete',
                              onTap: () async {
                                if (!await confirmDelete(context, 'post and all its comments')) return;
                                try {
                                  await store.deletePost(post.id);
                                  if (context.mounted) Navigator.of(context).pop();
                                } catch (e) {
                                  _error(e);
                                }
                              },
                            ),
                        ],
                      ),
                      const Divider(color: Color(0xFFF0EBF5)),
                      const SizedBox(height: 6),
                      const Text('Comments', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 10),
                      if (snap.connectionState == ConnectionState.waiting && !snap.hasData)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (thread.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: Text('No comments yet. Start the conversation!',
                                style: TextStyle(color: AppColors.textMuted)),
                          ),
                        ),
                      for (final (c, depth, parent) in thread)
                        _CommentTile(
                          comment: c,
                          depth: depth,
                          mine: !c.deleted && c.authorId == uid,
                          hearted: c.heartedByUser(uid),
                          replying: _replyingTo == c.id,
                          sending: _sending,
                          replyController: _reply,
                          onHeart: () => store.toggleHeartComment(post.id, c, uid).catchError(_error),
                          onReply: () => setState(() {
                            _replyingTo = c.id;
                            _reply.clear();
                          }),
                          onCancelReply: () => setState(() => _replyingTo = null),
                          onSendReply: () => _send(parentId: c.id, controller: _reply),
                          onDelete: () async {
                            if (!await confirmDelete(context, depth > 0 ? 'reply' : 'comment')) return;
                            if (_replyingTo == c.id) setState(() => _replyingTo = null);
                            try {
                              await store.deleteComment(post.id, c, parent: parent);
                            } catch (e) {
                              _error(e);
                            }
                          },
                        ),
                    ],
                  );
                },
              ),
            ),
            // Comment bar
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  NameAvatar(name: me?.shortName ?? ''),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _comment,
                      maxLength: 2000,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Add a comment…',
                        counterText: '',
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: _pill(AppColors.inputBorder),
                        enabledBorder: _pill(AppColors.inputBorder),
                        focusedBorder: _pill(AppColors.primary, 2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Send comment',
                    onPressed: _comment.text.trim().isEmpty || _sending
                        ? null
                        : () => _send(controller: _comment),
                    style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                    icon: const Icon(Icons.send_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  OutlineInputBorder _pill(Color c, [double w = 1.5]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(999),
        borderSide: BorderSide(color: c, width: w),
      );
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.depth,
    required this.mine,
    required this.hearted,
    required this.replying,
    required this.sending,
    required this.replyController,
    required this.onHeart,
    required this.onReply,
    required this.onCancelReply,
    required this.onSendReply,
    required this.onDelete,
  });

  final Comment comment;
  final int depth;
  final bool mine;
  final bool hearted;
  final bool replying;
  final bool sending;
  final TextEditingController replyController;
  final VoidCallback onHeart;
  final VoidCallback onReply;
  final VoidCallback onCancelReply;
  final VoidCallback onSendReply;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = comment;
    final indent = (depth > 3 ? 3 : depth) * 18.0;
    final kind = depth > 0 ? 'reply' : 'comment';

    return Container(
      margin: EdgeInsets.only(left: indent, bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      decoration: BoxDecoration(
        color: depth > 0 ? const Color(0xFFFBF9FD) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthorLine(
            author: c.author,
            role: c.role,
            time: DateHelpers.timeAgo(c.createdAt),
            size: 28,
            deleted: c.deleted,
          ),
          const SizedBox(height: 6),
          Text(
            c.deleted ? '[This $kind was deleted]' : c.text,
            style: TextStyle(
              fontSize: 14,
              height: 1.55,
              color: c.deleted ? AppColors.textMuted : AppColors.text,
              fontStyle: c.deleted ? FontStyle.italic : null,
            ),
          ),
          if (!c.deleted)
            Row(
              children: [
                HeartButton(hearted: hearted, count: c.hearts, onTap: onHeart, small: true),
                SmallAction(icon: Icons.reply_rounded, label: 'Reply', onTap: onReply, small: true),
                if (mine)
                  SmallAction(icon: Icons.delete_outline_rounded, label: 'Delete', onTap: onDelete, small: true),
              ],
            )
          else
            const SizedBox(height: 8),
          if (replying)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Replying to ${c.author}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.textMuted)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: replyController,
                    autofocus: true,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: 2000,
                    decoration: const InputDecoration(hintText: 'Write a reply…', counterText: ''),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(onPressed: onCancelReply, child: const Text('Cancel')),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 100,
                        child: ElevatedButton(
                          onPressed: sending ? null : onSendReply,
                          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40), shape: const StadiumBorder()),
                          child: const Text('Reply'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}