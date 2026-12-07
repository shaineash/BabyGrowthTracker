import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/prep_models.dart';
import '../../data/sample/checklist_data.dart';
import '../../data/services/app_state.dart';

/// Tasks tab: "Today's Dad Checklist" and "Preparing for Our Baby".
class FatherTasksTab extends StatefulWidget {
  const FatherTasksTab({super.key, required this.mode, required this.onModeChanged, required this.onBack});

  final int mode; // 0 today, 1 prep
  final ValueChanged<int> onModeChanged;
  final VoidCallback onBack;

  @override
  State<FatherTasksTab> createState() => _FatherTasksTabState();
}

class _FatherTasksTabState extends State<FatherTasksTab> {
  Future<void> _saved() async {
    final messenger = ScaffoldMessenger.of(context);
    await context.read<AppState>().saveNow();
    messenger.showSnackBar(const SnackBar(content: Text('Progress saved ✓')));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        PageHeader(
          title: widget.mode == 0 ? 'Today\'s Dad Checklist' : 'Preparing for Our Baby',
          onBack: widget.onBack,
        ),
        const SizedBox(height: 16),
        PillSegment(labels: const ['Today', 'Baby Preparation'], selected: widget.mode, onChanged: widget.onModeChanged),
        const SizedBox(height: 14),
        if (widget.mode == 0) _today(context) else _prep(context),
      ],
    );
  }

  Widget _today(BuildContext context) {
    final app = context.watch<AppState>();
    final tasks = [...dadDailyTasks, ...app.customDailyTasks];
    final done = app.checkedCount('dad', tasks.length);
    final pct = tasks.isEmpty ? 0 : (done / tasks.length * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('$done of ${tasks.length} tasks done',
                        style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.textMuted)),
                  ),
                  Text('$pct%',
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.primary)),
                ],
              ),
              const SizedBox(height: 8),
              RoundedProgress(value: pct / 100),
              const SizedBox(height: 10),
              Text(
                pct == 100
                    ? 'All done! Your support today truly matters.'
                    : 'Small acts of care make a big difference. Your support matters.',
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryDark, height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Column(
            children: [
              for (var i = 0; i < tasks.length; i++)
                CheckRow(text: tasks[i], checked: app.isChecked('dad-$i'), onChanged: (_) => app.toggleCheck('dad-$i')),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              SwitchListTile(
                value: app.dailyReminderOn,
                onChanged: (_) => app.toggleDailyReminder(),
                title: Text('Remind me at ${app.reminderTimeLabel}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                subtitle: const Text('Shown under the bell icon'),
              ),
              const Divider(height: 1, color: Color(0xFFF0EBF5)),
              ListTile(
                onTap: () => _pickTime(app),
                leading: const Icon(Icons.schedule_rounded, color: AppColors.primary),
                title: const Text('Change reminder time', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                trailing: Text(app.reminderTimeLabel,
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: _saved, child: const Text('Save Progress')),
      ],
    );
  }

  Future<void> _pickTime(AppState app) async {
    final (h, m) = app.reminderHourMinute;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: h, minute: m),
      helpText: 'Daily reminder time',
    );
    if (picked == null || !mounted) return;
    app.setReminderTime(picked.hour, picked.minute);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Reminder set for ${app.reminderTimeLabel} ✓')));
  }

  /// Small pop-up with one text field. Returns the text, or null on cancel.
  Future<String?> _askText({required String title, String initial = '', String hint = '', String action = 'Save'}) {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          maxLength: 80,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text), child: Text(action)),
        ],
      ),
    );
  }

  Future<bool> _confirm(String title, String message) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Widget _prep(BuildContext context) {
    final app = context.watch<AppState>();
    final (total, done) = app.prepProgress;
    final pct = total == 0 ? 0 : (done / total * 100).round();

    Widget group(PrepGroup g) {
      final count = g.items.where(app.isPrepChecked).length;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: AppCard(
          padding: const EdgeInsets.fromLTRB(8, 8, 0, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(g.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  ),
                  Text('$count/${g.items.length}',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13)),
                  PopupMenuButton<String>(
                    tooltip: 'Group options',
                    onSelected: (v) async {
                      if (v == 'rename') {
                        final name = await _askText(title: 'Rename group', initial: g.title);
                        if (name != null) app.renamePrepGroup(g, name);
                      } else if (v == 'delete') {
                        if (await _confirm('Remove "${g.title}"?', 'All items in this group will be removed.')) {
                          app.removePrepGroup(g);
                        }
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'rename', child: Text('Rename group')),
                      PopupMenuItem(value: 'delete', child: Text('Remove group')),
                    ],
                  ),
                ],
              ),
              for (final item in g.items)
                Row(
                  children: [
                    Expanded(
                      child: CheckRow(
                        text: item.text,
                        checked: app.isPrepChecked(item),
                        onChanged: (_) => app.togglePrep(item),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit item',
                      visualDensity: VisualDensity.compact,
                      onPressed: () async {
                        final text = await _askText(title: 'Edit item', initial: item.text);
                        if (text != null) app.editPrepItem(item, text);
                      },
                      icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.textMuted),
                    ),
                    IconButton(
                      tooltip: 'Remove item',
                      visualDensity: VisualDensity.compact,
                      onPressed: () async {
                        if (await _confirm('Remove item?', '"${item.text}" will be removed from the checklist.')) {
                          app.removePrepItem(g, item);
                        }
                      },
                      icon: const Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.error),
                    ),
                  ],
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () async {
                    final text = await _askText(title: 'Add item to ${g.title}', hint: 'e.g. Baby car seat', action: 'Add');
                    if (text != null) app.addPrepItem(g, text);
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add item'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('$done of $total items ready',
                        style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.textMuted)),
                  ),
                  Text('$pct%',
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.primary)),
                ],
              ),
              const SizedBox(height: 8),
              RoundedProgress(value: pct / 100),
              const SizedBox(height: 8),
              const Text('Tap ✎ to edit an item, 🗑 to remove it, or "Add item" to add your own.',
                  style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final g in app.prepGroups) group(g),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final name = await _askText(title: 'New group', hint: 'e.g. Car & travel', action: 'Add');
                  if (name != null) app.addPrepGroup(name);
                },
                icon: const Icon(Icons.playlist_add_rounded),
                label: const Text('Add group'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () async {
                  if (await _confirm('Reset checklist?', 'This restores the default list and clears your ticks.')) {
                    app.resetPrepToDefault();
                  }
                },
                child: const Text('Reset to default'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: _saved, child: const Text('Save Progress')),
      ],
    );
  }
}