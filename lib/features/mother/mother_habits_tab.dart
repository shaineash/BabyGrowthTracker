import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/sample/checklist_data.dart';
import '../../data/sample/recipe_data.dart';
import '../../data/services/app_state.dart';

/// Habits tab: "Healthy Mom, Healthy Habits".
class MotherHabitsTab extends StatefulWidget {
  const MotherHabitsTab({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<MotherHabitsTab> createState() => _MotherHabitsTabState();
}

class _MotherHabitsTabState extends State<MotherHabitsTab> {
  int _food = 0;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final items = momCareItems(app.user?.isPregnant ?? true);
    final done = app.checkedCount('momcare', items.length);
    final pct = (done / items.length * 100).round();
    final message = pct == 100
        ? 'Amazing — all done today!'
        : pct >= 60
            ? 'Almost there, keep going!'
            : 'Small steps add up. You\'ve got this!';
    final group = foodGroups[_food];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        PageHeader(title: 'Healthy Mom, Healthy Habits', onBack: widget.onBack),
        const SizedBox(height: 16),

        // Daily checklist
        AppCard(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SectionTitle(
                  'Daily Checklist',
                  trailing: Text('$pct%',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 20)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                child: RoundedProgress(value: pct / 100),
              ),
              for (var i = 0; i < items.length; i++)
                CheckRow(
                  text: items[i],
                  checked: app.isChecked('momcare-$i'),
                  onChanged: (_) => app.toggleCheck('momcare-$i'),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(message,
                          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
                    ),
                    OutlinedButton(
                      onPressed: () => app.resetChecks('momcare'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                      child: const Text('Reset day'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Healthy Food Guide
        const SectionTitle('Healthy Food Guide'),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.2,
          children: [
            for (var i = 0; i < foodGroups.length; i++)
              Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: i == _food ? AppColors.primary : AppColors.border,
                    width: i == _food ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => _food = i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(radius: 13, backgroundColor: foodGroups[i].color),
                      const SizedBox(height: 8),
                      Text(foodGroups[i].name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(group.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              BulletList(group.items),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Food Safety
        const AppCard(
          color: AppColors.yellowBg,
          bordered: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Food Safety',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.yellowText)),
              SizedBox(height: 8),
              BulletList([
                'Wash hands, fruits and vegetables before preparing food.',
                'Cook meat, fish and eggs thoroughly.',
                'Refrigerate leftovers within 2 hours.',
                'Avoid unpasteurized milk, raw seafood and alcohol.',
              ], fontSize: 14),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Healthy Lifestyle
        const AppCard(
          color: AppColors.lavender,
          bordered: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Healthy Lifestyle',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primaryDark)),
              SizedBox(height: 8),
              BulletList([
                'Get enough rest and sleep.',
                'Drink water throughout the day.',
                'Keep up good personal hygiene.',
                'Stay active only as approved by your healthcare provider.',
              ], fontSize: 14),
            ],
          ),
        ),
      ],
    );
  }
}