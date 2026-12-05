import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/sample/checklist_data.dart';
import '../../data/services/app_state.dart';

void openNotifications(BuildContext context, {required bool isFather}) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => NotificationsScreen(isFather: isFather)));
}

/// Notifications list + notification settings (on/off switches).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.isFather});

  final bool isFather;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final list = isFather ? fatherNotifications : motherNotifications;
    final settings = isFather ? fatherNotificationSettings : motherNotificationSettings;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            PageHeader(
              title: 'Notifications',
              trailing: TextButton(
                onPressed: () => app.markAllRead(list.map((n) => n.id)),
                child: const Text('Mark all read'),
              ),
            ),
            const SizedBox(height: 16),
            for (final n in list) ...[
              Builder(builder: (_) {
                final read = app.isNotificationRead(n.id);
                return Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  decoration: BoxDecoration(
                    color: read ? Colors.white : AppColors.lavender,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: read ? AppColors.border : const Color(0xFFD9CAEE)),
                  ),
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
                          onPressed: () => app.markNotificationRead(n.id),
                          style: TextButton.styleFrom(padding: EdgeInsets.zero, textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                          child: const Text('Mark as Read'),
                        )
                      else
                        const SizedBox(height: 8),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 8),
            const SectionTitle('Notification Settings'),
            const SizedBox(height: 10),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  for (final s in settings)
                    SwitchListTile(
                      value: app.notificationSetting(s),
                      onChanged: (_) => app.toggleNotificationSetting(s),
                      title: Text(s, style: const TextStyle(fontSize: 15)),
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