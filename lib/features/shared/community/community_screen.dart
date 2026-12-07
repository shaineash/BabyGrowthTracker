import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_helpers.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/community_models.dart';
import '../../../data/services/app_state.dart';
import '../../../data/services/auth_errors.dart';
import '../../../data/services/community_store.dart';
import 'community_notifications_screen.dart';
import 'community_widgets.dart';
import 'create_post_screen.dart';
import 'post_detail_screen.dart';

void openCommunity(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CommunityScreen()));
}

enum FeedSort { popular, newest, mine }

/// Reddit-style Parent Community feed (live from Firestore).
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  FeedSort _sort = FeedSort.popular;
  String _flair = 'All';
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    final me = context.read<AppState>().user;
    context.read<CommunityStore>().listen(me?.uid ?? '', name: me?.shortName, role: me?.roleLabel);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openCompose() async {
    final postId = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => CreatePostScreen(initialFlair: _flair == 'All' ? 'Tips' : _flair)),
    );
    if (postId != null && mounted) {
      setState(() => _sort = FeedSort.newest);
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => PostDetailScreen(postId: postId, justPosted: true)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<AppState>().user;
    final store = context.watch<CommunityStore>();
    final uid = me?.uid ?? '';
    final q = _search.text.trim().toLowerCase();

    final list = store.posts.where((p) {
      if (_sort == FeedSort.mine && p.authorId != uid) return false;
      if (_flair != 'All' && p.flair != _flair) return false;
      if (q.isNotEmpty && !'${p.title} ${p.body} ${p.author}'.toLowerCase().contains(q)) return false;
      return true;
    }).toList();

    int score(Post p) => p.hearts + p.commentCount * 2;
    if (_sort == FeedSort.popular) {
      list.sort((a, b) => score(b).compareTo(score(a)));
    } else {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      const BackCircleButton(),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Parent Community', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                            Text('Share. Support. Grow together.',
                                style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                      const CommunityBellButton(),
                      const SizedBox(width: 8),
                      NameAvatar(name: me?.shortName ?? ''),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Search posts',
                      prefixIcon: Icon(Icons.search_rounded),
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final f in ['All', ...communityFlairs])
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChipButton(
                              label: f,
                              selected: _flair == f,
                              onTap: () => setState(() => _flair = f),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    onTap: _openCompose,
                    child: Row(
                      children: [
                        NameAvatar(name: me?.shortName ?? ''),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('Share your thoughts or ask a question…',
                              style: TextStyle(fontSize: 15, color: AppColors.textMuted)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration:
                              BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(999)),
                          child: const Text('Post',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: PillSegment(
                          labels: const ['Popular', 'New', 'My Posts'],
                          selected: _sort.index,
                          onChanged: (i) => setState(() {
                            _sort = FeedSort.values[i];
                            if (_sort == FeedSort.mine) {
                              _flair = 'All';
                              _search.clear();
                            }
                          }),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text('${list.length} post${list.length == 1 ? '' : 's'}',
                          style: const TextStyle(fontSize: 13, color: AppColors.textMuted, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (store.loading && store.posts.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  if (store.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Expanded(child: Text(store.error!, style: const TextStyle(color: AppColors.error))),
                          TextButton(
                              onPressed: () => store.listen(uid, name: me?.shortName, role: me?.roleLabel),
                              child: const Text('Retry')),
                        ],
                      ),
                    ),
                  for (final p in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PostCard(post: p, uid: uid),
                    ),
                  if (list.isEmpty && !store.loading)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        children: [
                          Text(
                            _sort == FeedSort.mine
                                ? 'You haven\'t posted anything yet.'
                                : 'No posts here yet. Be the first to share!',
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 15),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: 220,
                            child: ElevatedButton(onPressed: _openCompose, child: const Text('Create a post')),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 4),
                  const Text(
                    'Be kind and respectful. Posts share personal experiences, not medical advice.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({required this.post, required this.uid});

  final Post post;
  final String uid;

  @override
  Widget build(BuildContext context) {
    final store = context.read<CommunityStore>();
    final p = post;
    final messenger = ScaffoldMessenger.of(context);
    void open() => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PostDetailScreen(postId: p.id)));
    final excerpt = p.body.length > 280 ? '${p.body.substring(0, 277)}…' : p.body;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AuthorLine(
                    author: p.author,
                    role: p.role,
                    time: DateHelpers.timeAgo(p.createdAt),
                    trailing: FlairChip(p.flair),
                  ),
                  if (p.title.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(p.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, height: 1.3)),
                  ],
                  if (excerpt.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(excerpt, style: const TextStyle(fontSize: 15, height: 1.5)),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Row(
              children: [
                HeartButton(
                  hearted: p.heartedByUser(uid),
                  count: p.hearts,
                  onTap: () => store.toggleHeartPost(p, uid).catchError(
                        (Object e) => messenger.showSnackBar(SnackBar(content: Text(friendlyAuthError(e)))),
                      ),
                ),
                SmallAction(icon: Icons.chat_bubble_outline_rounded, label: '${p.commentCount}', onTap: open),
                const Spacer(),
                if (p.authorId == uid)
                  SmallAction(
                    icon: Icons.delete_outline_rounded,
                    label: 'Delete',
                    onTap: () async {
                      if (!await confirmDelete(context, 'post')) return;
                      try {
                        await store.deletePost(p.id);
                      } catch (e) {
                        messenger.showSnackBar(SnackBar(content: Text(friendlyAuthError(e))));
                      }
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}