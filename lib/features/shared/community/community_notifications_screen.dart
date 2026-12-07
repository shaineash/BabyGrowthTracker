import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_helpers.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/community_models.dart';
import '../../../data/services/app_state.dart';
import '../../../data/services/auth_errors.dart';
import '../../../data/services/community_store.dart';
import 'post_detail_screen.dart';

/// Bell in the Parent Community header, with the number of unread
/// reactions, comments and replies on your posts.
class CommunityBellButton extends StatelessWidget {
  const CommunityBellButton({super.key});

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<CommunityStore>().unreadCount;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: unread == 0 ? 'Notifications' : '$unread new notifications',
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const CommunityNotificationsScreen())),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            side: const BorderSide(color: AppColors.border),
            fixedSize: const Size(44, 44),
          ),
          icon: Icon(unread > 0 ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
              color: unread > 0 ? AppColors.primary : AppColors.text),
        ),
        if (unread > 0)
          Positioned(
            right: -2,
            top: -2,
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(minWidth: 20),
                height: 20,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Text(unread > 99 ? '99+' : '$unread',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
              ),
            ),
          ),
      ],
    );
  }
}

/// List of reactions, comments and replies from other parents.
class CommunityNotificationsScreen extends StatelessWidget {
  const CommunityNotificationsScreen({super.key});

  static IconData _icon(String type) => switch (type) {
        'heart' || 'heartComment' => Icons.favorite_rounded,
        'reply' => Icons.reply_rounded,
        _ => Icons.chat_bubble_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AppState>().user?.uid ?? '';
    final store = context.watch<CommunityStore>();
    final list = store.notifications;
    final messenger = ScaffoldMessenger.of(context);

    Future<void> open(CommunityNotification n) async {
      if (!n.read) {
        store.markNotificationRead(uid, n.id).catchError((Object e) {
          messenger.showSnackBar(SnackBar(content: Text(friendlyAuthError(e))));
        });
      }
      if (store.byId(n.postId) == null) {
        messenger.showSnackBar(const SnackBar(content: Text('This post was deleted.')));
        return;
      }
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => PostDetailScreen(postId: n.postId)));
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            PageHeader(
              title: 'Notifications',
              trailing: store.unreadCount == 0
                  ? null
                  : TextButton(
                      onPressed: () => store.markAllNotificationsRead(uid).catchError(
                            (Object e) => messenger.showSnackBar(SnackBar(content: Text(friendlyAuthError(e)))),
                          ),
                      child: const Text('Mark all read'),
                    ),
            ),
            const SizedBox(height: 4),
            const Text('Reactions, comments and replies on your posts.',
                style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
            const SizedBox(height: 14),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Text(
                  'No notifications yet.\nWhen someone reacts, comments or replies to you, it shows here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, height: 1.5),
                ),
              ),
            for (final n in list) ...[
              Material(
                color: n.read ? Colors.white : AppColors.lavender,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => open(n),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: n.read ? AppColors.border : const Color(0xFFD9CAEE)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: n.type.startsWith('heart') ? const Color(0xFFFBE4E1) : AppColors.lavender,
                          child: Icon(_icon(n.type),
                              size: 20, color: n.type.startsWith('heart') ? AppColors.error : AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(n.message,
                                  style: TextStyle(
                                      fontSize: 15, fontWeight: n.read ? FontWeight.w700 : FontWeight.w900, height: 1.3)),
                              if (n.snippet.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text('“${n.snippet}”',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 14, color: AppColors.textMuted, height: 1.4)),
                              ],
                              const SizedBox(height: 4),
                              Text(DateHelpers.timeAgo(n.createdAt),
                                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                            ],
                          ),
                        ),
                        if (!n.read)
                          const Padding(
                            padding: EdgeInsets.only(top: 6, left: 6),
                            child: CircleAvatar(radius: 5, backgroundColor: AppColors.primary),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}