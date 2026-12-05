import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helpers.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/sample/guide_data.dart';
import '../../data/services/app_state.dart';
import '../../data/services/auth_errors.dart';
import '../../data/services/community_store.dart';
import 'article_screen.dart';
import 'baby_profile_screen.dart';
import 'notifications_screen.dart';

/// Profile & Settings tab (used by both Mother and Father dashboards).
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key, required this.isFather, required this.onBack, required this.onSection});

  final bool isFather;
  final VoidCallback onBack;
  final ValueChanged<String> onSection;

  Future<void> _logOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You can log back in anytime.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      final nav = Navigator.of(context);
      final community = context.read<CommunityStore>();
      await context.read<AppState>().logOut();
      await community.stop();
      nav.pushNamedAndRemoveUntil(Routes.welcome, (r) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final user = app.user;
    final setupRoute = isFather ? Routes.fatherSetup : Routes.motherSetup;
    final status = (user?.isPregnant ?? true)
        ? 'Week ${app.pregnancyWeek} · Due ${DateHelpers.format(app.dueDate)}'
        : 'Baby: ${app.babyName}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        PageHeader(title: 'Profile', onBack: onBack),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: isFather ? AppColors.deepPurple : AppColors.primary,
                child: Text(user?.initial ?? '?',
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.fullName ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    Text(user?.email ?? '', style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration:
                          BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(999)),
                      child: Text(
                        '${isFather ? 'Father' : 'Mother'} · $status',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryDark),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _familyCard(context, app, setupRoute),
        const SizedBox(height: 14),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _row('Edit Profile', () => Navigator.of(context).pushNamed(setupRoute)),
              _row('Edit Pregnancy Information', () => Navigator.of(context).pushNamed(setupRoute)),
              _row(
                'Edit Baby Profile',
                () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => BabyProfileScreen(isFather: isFather, onSection: onSection),
                )),
              ),
              _row('Notification Settings', () => openNotifications(context, isFather: isFather)),
              _row('Change Password', () async {
                final messenger = ScaffoldMessenger.of(context);
                final email = user?.email ?? '';
                try {
                  await app.sendPasswordReset(email);
                  messenger.showSnackBar(
                    SnackBar(content: Text('We sent a link to $email to change your password.')),
                  );
                } catch (e) {
                  messenger.showSnackBar(SnackBar(content: Text(friendlyAuthError(e))));
                }
              }),
              _row('Privacy Policy', () => openArticle(context, findArticle('privacy'))),
              _row('About Baby Growth Tracker', () => openArticle(context, findArticle('about'))),
              _row('Medical Disclaimer', () => openArticle(context, findArticle('disclaimer')), last: true),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => _logOut(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.error,
            side: const BorderSide(color: Color(0xFFE7B9B4), width: 1.5),
            minimumSize: const Size.fromHeight(52),
          ),
          child: const Text('Log Out'),
        ),
      ],
    );
  }

  /// Shows the Mother ↔ Father account link.
  Widget _familyCard(BuildContext context, AppState app, String setupRoute) {
    final user = app.user;
    final String title;
    final String text;
    Widget? action;

    if (isFather) {
      if (app.isLinkedToMother) {
        title = 'Linked to Mom';
        text = '${user?.partnerName ?? ''}\n${user?.linkedMotherEmail ?? ''}\n'
            'Due date, baby\'s name and birth date update automatically from Mom\'s account.';
        action = TextButton(
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Unlink from Mom?'),
                content: const Text('Her pregnancy and baby details will no longer update in your app.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: TextButton.styleFrom(foregroundColor: AppColors.error),
                    child: const Text('Unlink'),
                  ),
                ],
              ),
            );
            if (ok == true) await app.unlinkMother();
          },
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: const Text('Unlink'),
        );
      } else {
        title = 'Not linked to Mom';
        text = 'Link with Mom\'s full name and email to share her due date and baby details.';
        action = TextButton(
          onPressed: () => Navigator.of(context).pushNamed(setupRoute),
          child: const Text('Link now'),
        );
      }
    } else {
      final dads = app.linkedFatherNames;
      title = dads.isEmpty ? 'No Dad linked yet' : 'Linked with Dad';
      text = dads.isEmpty
          ? 'Dad can link to your account in his setup by entering your full name (${user?.fullName ?? ''}) '
              'and your email (${user?.email ?? ''}).'
          : '${dads.join(', ')} can see your due date, baby details and today\'s care progress.';
    }

    return AppCard(
      color: AppColors.lavender,
      bordered: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.family_restroom_rounded, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.primaryDark)),
                const SizedBox(height: 4),
                Text(text, style: const TextStyle(fontSize: 13, height: 1.5)),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }

  Widget _row(String title, VoidCallback onTap, {bool last = false}) => Column(
        children: [
          ListTile(
            onTap: onTap,
            title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
          if (!last) const Divider(height: 1, color: Color(0xFFF0EBF5)),
        ],
      );
}