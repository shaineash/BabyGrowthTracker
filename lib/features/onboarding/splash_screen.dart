import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/user_profile.dart';
import '../../data/services/app_state.dart';

/// Logo + tagline. Restores the saved login, then opens the right screen:
/// Welcome (logged out) · Role selection (no role yet) · Mother/Father dashboard.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final app = context.read<AppState>();
    await Future.wait([
      app.restoreSession(),
      Future<void>.delayed(const Duration(milliseconds: 1800)), // let the logo show
    ]);
    if (!mounted) return;
    final user = app.user;
    final next = user == null
        ? Routes.welcome
        : user.role == ParentRole.mother
            ? Routes.motherHome
            : user.role == ParentRole.father
                ? Routes.fatherHome
                : Routes.role;
    Navigator.of(context).pushReplacementNamed(next);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 200,
                  height: 200,
                  decoration: const BoxDecoration(color: AppColors.lavender, shape: BoxShape.circle),
                  child: const Icon(Icons.family_restroom_rounded, size: 110, color: AppColors.primary),
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.eco_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 10),
                    const Flexible(
                      child: Text('Baby Growth Tracker', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Growing together, every step of the way.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: AppColors.textMuted, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 32),
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
