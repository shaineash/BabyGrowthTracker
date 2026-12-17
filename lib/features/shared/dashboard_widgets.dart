import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helpers.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/baby_size_illustration.dart';
import '../../data/models/content_models.dart';
import '../../data/sample/pregnancy_data.dart';
import '../../data/services/app_state.dart';
import 'community/community_screen.dart';
import 'notifications_screen.dart';
import 'reminder_dialog.dart';

/// Greeting + Community button + Notifications bell (with unread badge).
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key, required this.title, required this.subtitle, required this.isFather});

  final String title;
  final String subtitle;
  final bool isFather;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final list = visibleNotifications(app, isFather: isFather);
    final unread = list.where((n) => !app.isNotificationRead(n.id)).length;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              Text(subtitle, style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
            ],
          ),
        ),
        _RoundIcon(
          icon: Icons.forum_outlined,
          tooltip: 'Community',
          onTap: () => openCommunity(context),
        ),
        const SizedBox(width: 8),
        Badge(
          isLabelVisible: unread > 0,
          label: Text('$unread'),
          backgroundColor: AppColors.primary,
          child: _RoundIcon(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Notifications',
            onTap: () => openNotifications(context, isFather: isFather),
          ),
        ),
      ],
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: Icon(icon, color: AppColors.text),
      ),
    );
  }
}

/// "Parent Community" promo card on Home.
class CommunityPromoCard extends StatelessWidget {
  const CommunityPromoCard({super.key, required this.text, required this.highlight});

  final String text;
  final String highlight;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.forum_outlined, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Parent Community', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                    Text(text, style: const TextStyle(fontSize: 13, height: 1.45, color: AppColors.textMuted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
            child: Text(highlight, style: const TextStyle(fontSize: 13, height: 1.45)),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => openCommunity(context),
            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
            child: const Text('Open Community'),
          ),
        ],
      ),
    );
  }
}

/// "Upcoming Reminders" card.
class ReminderCard extends StatelessWidget {
  const ReminderCard({super.key, required this.isFather});

  final bool isFather;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final reminders = app.upcomingReminders;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text('Upcoming Reminders', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 4),
          if (reminders.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(8, 6, 8, 10),
              child: Text('No reminders yet. Create one for checkups, vaccines or anything you don\'t want to forget.',
                  style: TextStyle(fontSize: 14, color: AppColors.textMuted, height: 1.45)),
            ),
          for (final r in reminders.take(4))
            ListTile(
              onTap: () => openNotifications(context, isFather: isFather),
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: Container(
                width: 48,
                height: 50,
                decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(DateHelpers.monthShort(r.date),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
                    Text('${r.date.day}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w900, height: 1, color: AppColors.primaryDark)),
                  ],
                ),
              ),
              title: Text(r.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              subtitle: Text(r.detail, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
              trailing: IconButton(
                tooltip: 'Delete reminder',
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                onPressed: () => confirmDeleteReminder(context, r),
              ),
            ),
          if (reminders.length > 4)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TextButton(
                onPressed: () => openNotifications(context, isFather: isFather),
                child: Text('See all ${reminders.length} reminders'),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
            child: reminders.isEmpty
                ? ElevatedButton.icon(
                    onPressed: () => showCreateReminderDialog(context, isFather: isFather),
                    icon: const Icon(Icons.add_alarm_rounded),
                    label: const Text('Create Reminders'),
                  )
                : OutlinedButton.icon(
                    onPressed: () => showCreateReminderDialog(context, isFather: isFather),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add Reminder'),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Square tile in a 3-column grid (Mother's Wellness, Father's Learning Guide).
class MenuTile extends StatelessWidget {
  const MenuTile({super.key, required this.label, required this.index, required this.onTap});

  final String label;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LetterBadge(letter: label[0], index: index),
          const SizedBox(height: 8),
          Text(label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, height: 1.2)),
        ],
      ),
    );
  }
}

/// 3-column grid of [MenuTile]s.
class MenuGrid extends StatelessWidget {
  const MenuGrid({super.key, required this.items});

  final List<(String, VoidCallback)> items;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.05,
      children: [
        for (var i = 0; i < items.length; i++) MenuTile(label: items[i].$1, index: i, onTap: items[i].$2),
      ],
    );
  }
}

/// Purple pregnancy progress card used on both Home screens.
class PregnancyProgressCard extends StatelessWidget {
  const PregnancyProgressCard({
    super.key,
    required this.color,
    required this.buttonLabel,
    required this.onButton,
    required this.babyLine,
  });

  final Color color;
  final String buttonLabel;
  final VoidCallback onButton;
  final String babyLine;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final week = app.pregnancyWeek;
    final left = 40 - week;

    return AppCard(
      color: color,
      bordered: false,
      padding: const EdgeInsets.all(20),
      child: DefaultTextStyle(
        style: const TextStyle(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Pregnancy progress',
                          style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w700)),
                      Text('Week $week',
                          style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration:
                      BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(999)),
                  child: Text(DateHelpers.trimesterLabel(week),
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            RoundedProgress(value: week / 40, color: Colors.white, background: Colors.white24),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text('Due ${DateHelpers.format(app.dueDate)}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
                Text(left <= 0 ? 'Due now' : '$left weeks to go',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  BabySizeIllustration(week: weekInfo(week), size: 76, background: Colors.white24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(babyLine, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5)),
                        if (weekInfo(week).measurements.isNotEmpty)
                          Text(weekInfo(week).measurements,
                              style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onButton,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: color,
                minimumSize: const Size.fromHeight(46),
              ),
              child: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card shown instead of the pregnancy card when the baby is already born.
class BabyStatusCard extends StatelessWidget {
  const BabyStatusCard({super.key, required this.color, required this.onButton});

  final Color color;
  final VoidCallback onButton;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final birth = app.user?.babyBirthDate;
    final age = birth == null ? 'Add a birth date in your profile' : DateHelpers.ageLabel(birth);

    return AppCard(
      color: color,
      bordered: false,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Your little one',
              style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w700)),
          Text(app.babyName, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
          Text(age, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onButton,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: color,
              minimumSize: const Size.fromHeight(46),
            ),
            child: const Text('View Milestones'),
          ),
        ],
      ),
    );
  }
}