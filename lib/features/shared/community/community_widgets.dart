import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

const _avatarColors = [
  AppColors.primary,
  AppColors.deepPurple,
  AppColors.green,
  AppColors.blue,
  Color(0xFF8A3624),
  AppColors.yellowText,
];

/// Round avatar with the first letter of the name.
class NameAvatar extends StatelessWidget {
  const NameAvatar({super.key, required this.name, this.size = 36, this.deleted = false});

  final String name;
  final double size;
  final bool deleted;

  @override
  Widget build(BuildContext context) {
    final color = deleted ? AppColors.inputBorder : _avatarColors[name.hashCode.abs() % _avatarColors.length];
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: color,
      child: Text(
        deleted || name.isEmpty ? '?' : name[0].toUpperCase(),
        style: TextStyle(
          color: deleted ? AppColors.textMuted : Colors.white,
          fontSize: size * 0.42,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

/// "Mom" / "Dad" pill.
class RoleBadge extends StatelessWidget {
  const RoleBadge(this.role, {super.key});

  final String role;

  @override
  Widget build(BuildContext context) {
    final dad = role == 'Dad';
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: dad ? AppColors.blueBg : AppColors.lavender,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(role,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: dad ? AppColors.blue : AppColors.primaryDark)),
    );
  }
}

/// Topic chip like "Pregnancy".
class FlairChip extends StatelessWidget {
  const FlairChip(this.flair, {super.key});

  final String flair;

  static const _colors = {
    'Pregnancy': [AppColors.lavender, AppColors.primaryDark],
    'Newborn': [AppColors.yellowBg, AppColors.yellowText],
    'Toddler': [AppColors.greenBg, AppColors.green],
    'Nutrition': [Color(0xFFFDE8DF), Color(0xFF8A3624)],
    'Dads': [AppColors.blueBg, AppColors.blue],
    'Tips': [AppColors.lavenderLight, Color(0xFF4A3F57)],
  };

  @override
  Widget build(BuildContext context) {
    final c = _colors[flair] ?? _colors['Tips']!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c[0], borderRadius: BorderRadius.circular(999)),
      child: Text(flair, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: c[1])),
    );
  }
}

/// Author line: avatar, name, role badge, time.
class AuthorLine extends StatelessWidget {
  const AuthorLine({
    super.key,
    required this.author,
    required this.role,
    required this.time,
    this.size = 36,
    this.trailing,
    this.deleted = false,
  });

  final String author;
  final String role;
  final String time;
  final double size;
  final Widget? trailing;
  final bool deleted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        NameAvatar(name: author, size: size, deleted: deleted),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(deleted ? 'Deleted' : author,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: size < 32 ? 13 : 14, fontWeight: FontWeight.w800)),
                  ),
                  if (!deleted) RoleBadge(role),
                ],
              ),
              Text(time, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Heart toggle with count.
class HeartButton extends StatelessWidget {
  const HeartButton({super.key, required this.hearted, required this.count, required this.onTap, this.small = false});

  final bool hearted;
  final int count;
  final VoidCallback onTap;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: hearted ? AppColors.heartBg : Colors.transparent,
        foregroundColor: hearted ? AppColors.heart : AppColors.textMuted,
        minimumSize: Size(0, small ? 36 : 40),
        padding: EdgeInsets.symmetric(horizontal: small ? 10 : 12),
        shape: const StadiumBorder(),
        textStyle: TextStyle(fontSize: small ? 13 : 14, fontWeight: FontWeight.w800),
      ),
      icon: Icon(hearted ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: small ? 16 : 20),
      label: Text('$count'),
    );
  }
}

/// Small grey text button with an icon (Comments, Reply, Delete).
class SmallAction extends StatelessWidget {
  const SmallAction({super.key, required this.icon, required this.label, required this.onTap, this.small = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textMuted,
        minimumSize: Size(0, small ? 36 : 40),
        padding: EdgeInsets.symmetric(horizontal: small ? 10 : 12),
        shape: const StadiumBorder(),
        textStyle: TextStyle(fontSize: small ? 13 : 14, fontWeight: FontWeight.w800),
      ),
      icon: Icon(icon, size: small ? 16 : 20),
      label: Text(label),
    );
  }
}

/// Confirmation dialog for deleting posts/comments/replies.
Future<bool> confirmDelete(BuildContext context, String what) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Delete this $what?'),
      content: const Text('This can\'t be undone.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return ok ?? false;
}