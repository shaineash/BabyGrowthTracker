import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/sample/checklist_data.dart';
import '../../data/services/app_state.dart';
import 'father_home_tab.dart';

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
  final _newItem = TextEditingController();

  @override
  void dispose() {
    _newItem.dispose();
    super.dispose();
  }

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
          child: SwitchListTile(
            value: app.dailyReminderOn,
            onChanged: (_) => app.toggleDailyReminder(),
            title: const Text('Remind me at 8:00 PM', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: _saved, child: const Text('Save Progress')),
      ],
    );
  }

  Widget _prep(BuildContext context) {
    final app = context.watch<AppState>();
    final (total, done) = FatherHomeTab.prepProgress(app);
    final pct = total == 0 ? 0 : (done / total * 100).round();

    Widget category(String title, List<String> items, String keyPrefix) {
      final count = app.checkedCount(keyPrefix, items.length);
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: AppCard(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SectionTitle(
                  title,
                  trailing: Text('$count/${items.length}',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13)),
                ),
              ),
              for (var i = 0; i < items.length; i++)
                CheckRow(
                  text: items[i],
                  checked: app.isChecked('$keyPrefix-$i'),
                  onChanged: (_) => app.toggleCheck('$keyPrefix-$i'),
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
                  const Expanded(
                    child: Text('Preparing for Our Baby',
                        style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.textMuted)),
                  ),
                  Text('$pct%',
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.primary)),
                ],
              ),
              const SizedBox(height: 8),
              RoundedProgress(value: pct / 100),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (var c = 0; c < babyPrepCategories.length; c++)
          category(babyPrepCategories[c].title, babyPrepCategories[c].items, 'prep$c'),
        if (app.customPrepItems.isNotEmpty) category('My Items', app.customPrepItems, 'prepx'),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Add Custom Item', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newItem,
                      decoration: const InputDecoration(hintText: 'e.g. Baby car seat'),
                      onSubmitted: (_) => _add(app),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 80,
                    child: ElevatedButton(onPressed: () => _add(app), child: const Text('Add')),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: _saved, child: const Text('Save Progress')),
      ],
    );
  }

  void _add(AppState app) {
    if (_newItem.text.trim().isEmpty) return;
    app.addPrepItem(_newItem.text);
    _newItem.clear();
  }
}