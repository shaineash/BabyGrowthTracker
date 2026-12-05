import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helpers.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/sample/checklist_data.dart';
import '../../data/sample/guide_data.dart';
import '../../data/sample/pregnancy_data.dart';
import '../../data/services/app_state.dart';
import '../shared/article_screen.dart';
import '../shared/dashboard_widgets.dart';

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
    final done = app.checkedCount('momcare', momDailyCare.length);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        DashboardHeader(
          title: '${DateHelpers.greeting()}, $name!',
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

        // B. Today's Maternal Care
        AppCard(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SectionTitle(
                  'Today\'s Maternal Care',
                  trailing: Text('$done of ${momDailyCare.length}',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13)),
                ),
              ),
              for (var i = 0; i < momDailyCare.length; i++)
                CheckRow(
                  text: momDailyCare[i],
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
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [AppColors.yellowBg, Color(0xFFE6C66A)]),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CardLabel('Baby this week · Week ${app.pregnancyWeek}'),
                      const SizedBox(height: 4),
                      Text(wk.baby, style: const TextStyle(fontSize: 14, height: 1.5)),
                      TextButton(
                        onPressed: () => onOpenGrowth(0),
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

        // D. Mother's Wellness
        const SectionTitle('Mother\'s Wellness'),
        const SizedBox(height: 10),
        MenuGrid(items: [
          ('Nutrition', () => openArticle(context, findArticle('nutrition'))),
          ('Rest & Sleep', () => openArticle(context, findArticle('rest'))),
          ('Emotional Wellness', () => openArticle(context, findArticle('emotional'))),
          ('Physical Changes', () => openArticle(context, findArticle('changes'))),
          ('Prenatal Care', () => openArticle(context, findArticle('prenatal'))),
          ('Healthy Lifestyle', () => openArticle(context, findArticle('lifestyle'))),
        ]),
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
        ReminderCard(reminders: motherReminders(), isFather: false),
        const SizedBox(height: 16),
        const DisclaimerText(),
      ],
    );
  }
}
