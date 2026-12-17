import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/app_state.dart';
import '../../data/services/community_store.dart';

/// Asks "Log out?" and, if confirmed, logs out and returns to Welcome.
Future<void> confirmLogOut(BuildContext context, {String? message}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Log out?'),
      content: Text(message ?? 'You can log back in anytime.'),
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

/// Round log-out icon used instead of a back button right after sign up
/// (role selection and "personalize your journey").
class LogOutIconButton extends StatelessWidget {
  const LogOutIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => confirmLogOut(
          context,
          message: 'Your setup is not finished yet. You can log back in anytime to continue.',
        ),
        child: const SizedBox(
          width: 44,
          height: 44,
          child: Icon(Icons.logout_rounded, color: AppColors.error, size: 22, semanticLabel: 'Log out'),
        ),
      ),
    );
  }
}