import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/user_profile.dart';
import '../../data/services/app_state.dart';

class RoleSelectScreen extends StatefulWidget {
  const RoleSelectScreen({super.key});

  @override
  State<RoleSelectScreen> createState() => _RoleSelectScreenState();
}

class _RoleSelectScreenState extends State<RoleSelectScreen> {
  ParentRole? _role;

  void _continue() {
    final role = _role;
    if (role == null) return;
    context.read<AppState>().setRole(role);
    Navigator.of(context).pushNamed(role == ParentRole.mother ? Routes.motherSetup : Routes.fatherSetup);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BackCircleButton(
                onPressed: () async {
                  final nav = Navigator.of(context);
                  await context.read<AppState>().logOut();
                  nav.pushNamedAndRemoveUntil(Routes.welcome, (r) => false);
                },
              ),
              const SizedBox(height: 16),
              const Text('How will you use Baby Growth Tracker?',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, height: 1.2)),
              const SizedBox(height: 6),
              const Text('Choose your role so we can personalize your parenting journey.',
                  style: TextStyle(fontSize: 15, color: AppColors.textMuted)),
              const SizedBox(height: 20),
              _RoleCard(
                icon: Icons.pregnant_woman_rounded,
                title: 'I am a Mother',
                text: 'Explore pregnancy, maternal wellness, baby development, and healthy habits.',
                selected: _role == ParentRole.mother,
                onTap: () => setState(() => _role = ParentRole.mother),
              ),
              const SizedBox(height: 14),
              _RoleCard(
                icon: Icons.man_rounded,
                title: 'I am a Father',
                text: 'Learn how to support Mom, prepare for the baby, and become an involved parent.',
                selected: _role == ParentRole.father,
                onTap: () => setState(() => _role = ParentRole.father),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: _role == null ? null : _continue,
                child: Text(_role == null ? 'Select a role to continue' : 'Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 2.5 : 1.5),
        boxShadow: selected
            ? const [BoxShadow(color: Color(0x2E6B3FA0), blurRadius: 18, offset: Offset(0, 6))]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: const BoxDecoration(color: AppColors.lavender, shape: BoxShape.circle),
                  child: Icon(icon, size: 50, color: AppColors.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Text(text, style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textMuted)),
                    ],
                  ),
                ),
                if (selected) const Icon(Icons.check_circle_rounded, color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
