import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(999)),
                child: const Text('Baby Growth Tracker',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Your Journey to Parenthood Starts Here',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, height: 1.15)),
            const SizedBox(height: 10),
            const Text(
              'Learn, prepare, and grow together. Your guide to pregnancy, baby care, and parenting from pregnancy to early childhood.',
              style: TextStyle(fontSize: 15, height: 1.55, color: AppColors.textMuted),
            ),
            const SizedBox(height: 20),
            const _IntroCard(
              icon: Icons.trending_up_rounded,
              bg: AppColors.lavender,
              fg: AppColors.primary,
              title: 'Track Your Baby\'s Growth',
              text: 'Follow pregnancy stages and your child\'s developmental milestones.',
            ),
            const SizedBox(height: 12),
            const _IntroCard(
              icon: Icons.menu_book_rounded,
              bg: AppColors.yellowBg,
              fg: AppColors.yellowText,
              title: 'Learn Proper Care',
              text: 'Discover maternal health, newborn care, nutrition, and parenting guides.',
            ),
            const SizedBox(height: 12),
            const _IntroCard(
              icon: Icons.people_alt_rounded,
              bg: AppColors.greenBg,
              fg: AppColors.green,
              title: 'Grow Together',
              text: 'Encourage mothers and fathers to share responsibilities and support each other.',
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pushNamed(Routes.signUp),
              child: const Text('Get Started'),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Already have an account?', style: TextStyle(color: AppColors.textMuted)),
                TextButton(
                  onPressed: () => Navigator.of(context).pushNamed(Routes.login),
                  child: const Text('Log In'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard({required this.icon, required this.bg, required this.fg, required this.title, required this.text});

  final IconData icon;
  final Color bg;
  final Color fg;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: fg),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(text, style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
