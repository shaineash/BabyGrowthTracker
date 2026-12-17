import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/content_models.dart';
import '../../core/utils/date_helpers.dart';
import '../../data/sample/checklist_data.dart';
import '../../data/services/app_state.dart';
import 'reminder_dialog.dart';

/// Bell icon → the reminder notifications only.
void openNotifications(BuildContext context, {required bool isFather}) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => NotificationsScreen(isFather: isFather)));
}

/// Profile → Notification Settings (on/off switches only).
void openNotificationSettings(BuildContext context, {required bool isFather}) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => NotificationSettingsScreen(isFather: isFather)));
}

/// Reminders shown under the bell, hiding those whose setting is switched off.
List<AppNotification> visibleNotifications(AppState app, {required bool isFather}) {
  String when(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '${DateHelpers.monthShort(d)} ${d.day} · $h:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  // Only the reminders the parent created (nothing is added automatically).
  final base = [
    for (final r in app.upcomingReminders)
      AppNotification(
        id: 'r-${r.id}',
        title: r.title,
        description: r.detail,
        when: when(r.date),
        setting: r.category,
      ),
  ];
  return [
    if (isFather && app.dailyReminderOn)
      AppNotification(
        id: 'daily-${app.reminderTime}',
        title: 'Daily Dad checklist',
        description: 'Check today\'s tasks and see how you can help Mom.',
        when: 'Every day · ${app.reminderTimeLabel}',
        setting: 'Daily Dad tasks',
      ),
    ...base,
  ].where((n) => n.setting.isEmpty || app.notificationSetting(n.setting)).toList();
}

/// The reminder notifications list.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.isFather});

  final bool isFather;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final list = visibleNotifications(app, isFather: isFather);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            PageHeader(
              title: 'Notifications',
              trailing: list.isEmpty
                  ? null
                  : TextButton(
                      onPressed: () => app.markAllRead(list.map((n) => n.id)),
                      child: const Text('Mark all read'),
                    ),
            ),
            const SizedBox(height: 16),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Text(
                  'No reminders yet.\nCreate one with the button below.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, height: 1.5),
                ),
              ),
            OutlinedButton.icon(
              onPressed: () => showCreateReminderDialog(context, isFather: isFather),
              icon: const Icon(Icons.add_alarm_rounded),
              label: const Text('Create Reminder'),
            ),
            const SizedBox(height: 12),
            for (final n in list) ...[
              _NotificationTile(n: n, read: app.isNotificationRead(n.id), onRead: () => app.markNotificationRead(n.id)),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.n, required this.read, required this.onRead});

  final AppNotification n;
  final bool read;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: read ? Colors.white : AppColors.lavender,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: read ? AppColors.border : const Color(0xFFD9CAEE)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2, right: 10),
            child: Icon(Icons.alarm_rounded, color: AppColors.primary, size: 22),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(n.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                    ),
                    Text(n.when, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(n.description, style: const TextStyle(fontSize: 14, height: 1.5)),
                if (!read)
                  TextButton(
                    onPressed: onRead,
                    style: TextButton.styleFrom(
                        padding: EdgeInsets.zero, textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                    child: const Text('Mark as Read'),
                  )
                else
                  const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// On/off switches for each kind of reminder.
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key, required this.isFather});

  final bool isFather;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final settings = isFather ? fatherNotificationSettings : motherNotificationSettings;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            const PageHeader(title: 'Notification Settings'),
            const SizedBox(height: 6),
            const Text('Choose which reminders appear under the bell.',
                style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  for (final s in settings)
                    SwitchListTile(
                      value: app.notificationSetting(s),
                      onChanged: (_) => app.toggleNotificationSetting(s),
                      title: Text(s, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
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