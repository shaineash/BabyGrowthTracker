import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/baby_size_illustration.dart';
import '../../data/sample/checklist_data.dart';
import '../../data/sample/child_wellness_data.dart';
import '../../data/sample/guide_data.dart';
import '../../data/sample/pregnancy_data.dart';
import '../../data/sample/wellness_data.dart';
import '../../data/services/app_state.dart';
import '../shared/article_screen.dart';
import '../shared/baby_development_screen.dart';
import '../shared/dashboard_widgets.dart';
import '../shared/guide_topic_screen.dart';

/// Mother's Home dashboard.
class MotherHomeTab extends StatelessWidget {
  const MotherHomeTab({super.key, required this.onOpenGrowth, required this.onOpenHabits});

  /// mode: 0 = pregnancy, 1 = child milestones
  final ValueChanged<int> onOpenGrowth;
  final VoidCallback onOpenHabits;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final user = app.user;
    final pregnant = user?.isPregnant ?? true;
    final name = (user?.greetingName.isNotEmpty ?? false) ? user!.greetingName : 'Mom';
    final wk = weekInfo(app.pregnancyWeek);
    final careItems = momCareItems(pregnant);
    final done = app.checkedCount('momcare', careItems.length);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        DashboardHeader(
          title: 'Hello, $name!',
          subtitle: 'Take care of yourself and your little one today.',
          isFather: false,
        ),
        const SizedBox(height: 16),

        // A. Pregnancy progress (or baby card when born)
        if (pregnant)
          PregnancyProgressCard(
            color: AppColors.primary,
            buttonLabel: 'View Baby\'s Development',
            onButton: () => onOpenGrowth(0),
            babyLine: '${wk.size} — ${wk.stage}',
          )
        else
          BabyStatusCard(color: AppColors.primary, onButton: () => onOpenGrowth(1)),
        const SizedBox(height: 16),

        // B. Today's Maternal Care (before birth) / Mom & Baby Care (after birth)
        AppCard(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SectionTitle(
                  momCareTitle(pregnant),
                  trailing: Text('$done of ${careItems.length}',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13)),
                ),
              ),
              for (var i = 0; i < careItems.length; i++)
                CheckRow(
                  text: careItems[i],
                  checked: app.isChecked('momcare-$i'),
                  onChanged: (_) => app.toggleCheck('momcare-$i'),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: OutlinedButton(onPressed: onOpenHabits, child: const Text('View Today\'s Checklist')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // C. Baby's development this week
        if (pregnant) ...[
          AppCard(
            child: Row(
              children: [
                BabySizeIllustration(week: wk, size: 80, background: AppColors.lavender),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CardLabel('Baby this week · Week ${app.pregnancyWeek}'),
                      const SizedBox(height: 4),
                      Text(wk.baby, style: const TextStyle(fontSize: 14, height: 1.5)),
                      TextButton(
                        onPressed: () => openBabyDevelopment(context),
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        child: const Text('Read More'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Parent Community
        const CommunityPromoCard(
          text: 'Share your thoughts, ask questions, and support other parents.',
          highlight: 'Trending: “Week 20 ultrasound today!” · 24 hearts',
        ),
        const SizedBox(height: 20),

        // D. Mother's Wellness (pregnant) / Child Wellness (after birth)
        if (pregnant) ...[
          const SectionTitle('Mother\'s Wellness'),
          const SizedBox(height: 10),
          MenuGrid(items: [
            for (final id in wellnessIds) (wellnessTitles[id]!, () => openWellness(context, id)),
          ]),
        ] else ...[
          SectionTitle('Child Wellness', trailing: Text(childGroupShort[childGroupOf(app.babyAgeMonths)],
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13))),
          const SizedBox(height: 10),
          MenuGrid(items: [
            for (final id in childWellnessIds) (childWellnessTitles[id]!, () => openChildWellness(context, id)),
          ]),
        ],
        const SizedBox(height: 16),

        // E. Partner support
        AppCard(
          color: AppColors.lavender,
          bordered: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Dad can help you today',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primaryDark)),
              const SizedBox(height: 8),
              const BulletList([
                'Help prepare meals',
                'Assist with household chores',
                'Go with you to appointments',
                'Give emotional support and help you rest',
              ], fontSize: 14),
              const SizedBox(height: 4),
              ElevatedButton(
                onPressed: () => openArticle(context, findArticle('learn-dadhelp')),
                style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
                child: const Text('View Dad\'s Guide'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // F. Upcoming reminders
        const ReminderCard(isFather: false),
        const SizedBox(height: 16),
        const DisclaimerText(),
      ],
    );
  }
}