import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helpers.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/content_models.dart';
import '../../data/sample/checklist_data.dart';
import '../../data/services/app_state.dart';

/// Pop-up to create a reminder (title, type, date, time, note).
Future<void> showCreateReminderDialog(BuildContext context, {required bool isFather}) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => _CreateReminderDialog(isFather: isFather),
  );
  if (saved == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reminder created ✓')));
  }
}

/// Asks before deleting a reminder.
Future<void> confirmDeleteReminder(BuildContext context, Reminder r) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete this reminder?'),
      content: Text('"${r.title}" on ${DateHelpers.format(r.date)} will be removed.'),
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
  if (ok == true && context.mounted) context.read<AppState>().removeReminder(r);
}

class _CreateReminderDialog extends StatefulWidget {
  const _CreateReminderDialog({required this.isFather});

  final bool isFather;

  @override
  State<_CreateReminderDialog> createState() => _CreateReminderDialogState();
}

class _CreateReminderDialogState extends State<_CreateReminderDialog> {
  final _title = TextEditingController();
  final _note = TextEditingController();
  DateTime? _date;
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
  late String _category;
  bool _tried = false;

  List<String> get _categories => widget.isFather ? fatherNotificationSettings : motherNotificationSettings;

  @override
  void initState() {
    super.initState();
    _category = _categories.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (_title.text.trim().isEmpty || _date == null) {
      setState(() => _tried = true);
      return;
    }
    final d = _date!;
    context.read<AppState>().addReminder(
          title: _title.text,
          date: DateTime(d.year, d.month, d.day, _time.hour, _time.minute),
          note: _note.text,
          category: _category,
        );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return AlertDialog(
      title: const Text('Create Reminder'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const RequiredNote(),
            const SizedBox(height: 10),
            LabeledField(
              label: 'Title',
              required: true,
              controller: _title,
              hint: 'e.g. Pediatric checkup',
              textCapitalization: TextCapitalization.sentences,
              errorText: _tried && _title.text.trim().isEmpty ? 'Please enter a title.' : null,
              onChanged: (_) {
                if (_tried) setState(() {});
              },
            ),
            const SizedBox(height: 12),
            const Text('Type', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _category,
              isExpanded: true,
              items: [for (final c in _categories) DropdownMenuItem(value: c, child: Text(c))],
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            const SizedBox(height: 12),
            DateField(
              label: 'Date',
              required: true,
              value: _date,
              firstDate: DateTime(now.year, now.month, now.day),
              lastDate: DateTime(now.year + 3),
              errorText: _tried && _date == null ? 'Please choose a date.' : null,
              onChanged: (d) => setState(() => _date = d),
            ),
            const SizedBox(height: 12),
            const Text('Time', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: () async {
                final t = await showTimePicker(context: context, initialTime: _time);
                if (t != null) setState(() => _time = t);
              },
              icon: const Icon(Icons.schedule_rounded),
              label: Text(_time.format(context)),
            ),
            const SizedBox(height: 12),
            LabeledField(label: 'Note', optional: true, controller: _note, hint: 'e.g. Bring the baby book'),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        TextButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}