import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/content_models.dart';
import '../../data/sample/checklist_data.dart';
import '../../data/sample/guide_data.dart';
import '../../data/sample/pregnancy_data.dart';
import '../../data/services/app_state.dart';
import '../shared/article_screen.dart';
import '../shared/dashboard_widgets.dart';

/// Father's Home dashboard.
class FatherHomeTab extends StatelessWidget {
  const FatherHomeTab({
    super.key,
    required this.onOpenSupport,
    required this.onOpenBaby,
    required this.onOpenTasks,
  });

  final VoidCallback onOpenSupport;
  final ValueChanged<int> onOpenBaby; // 0 newborn, 1 growing, 2 recipe
  final ValueChanged<int> onOpenTasks; // 0 today, 1 prep

  /// Total and checked items in the baby preparation checklist.
  static (int, int) prepProgress(AppState app) {
    var total = 0, done = 0;
    for (var c = 0; c < babyPrepCategories.length; c++) {
      for (var i = 0; i < babyPrepCategories[c].items.length; i++) {
        total++;
        if (app.isChecked('prep$c-$i')) done++;
      }
    }
    for (var i = 0; i < app.customPrepItems.length; i++) {
      total++;
      if (app.isChecked('prepx-$i')) done++;
    }
    return (total, done);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final user = app.user;
    final pregnant = user?.isPregnant ?? true;
    final name = (user?.greetingName.isNotEmpty ?? false) ? user!.greetingName : 'Dad';
    final wk = weekInfo(app.pregnancyWeek);
    final tasks = [...dadDailyTasks, ...app.customDailyTasks];
    final tasksDone = app.checkedCount('dad', tasks.length);
    final (prepTotal, prepDone) = prepProgress(app);
    final prepPct = prepTotal == 0 ? 0 : (prepDone / prepTotal * 100).round();

    // A "this week" article built from the pregnancy data.
    final weekArticle = GuideArticle(
      id: 'week-${app.pregnancyWeek}',
      kind: ArticleKind.learn,
      title: 'Week ${app.pregnancyWeek}: What\'s Happening',
      intro: wk.baby,
      tips: [
        'Mom may notice: ${wk.mom}',
        wk.tip,
        'Offer to help her rest and take on extra chores.',
        'Talk to the baby — from about week 18 they can start to hear your voice.',
      ],
      reminder: 'Encourage Mom to call her provider about any worrying symptoms.',
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        DashboardHeader(title: 'Hello, $name!', subtitle: 'Being present makes a difference.', isFather: true),
        const SizedBox(height: 16),

        // A. Pregnancy progress
        if (pregnant)
          PregnancyProgressCard(
            color: AppColors.deepPurple,
            buttonLabel: 'Learn About This Week',
            onButton: () => openArticle(context, weekArticle),
            babyLine: wk.baby,
          )
        else
          BabyStatusCard(color: AppColors.deepPurple, onButton: () => onOpenBaby(1)),
        const SizedBox(height: 16),

        // Linked to Mom: her "Today's Maternal Care" progress
        if (app.momCareToday case (final done, final total)) ...[
          AppCard(
            color: AppColors.lavender,
            bordered: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.favorite_rounded, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${(user?.partnerName.trim().isNotEmpty ?? false) ? user!.partnerName.trim().split(' ').first : 'Mom'}\'s care today',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primaryDark),
                      ),
                    ),
                    Text('$done of $total',
                        style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primary)),
                  ],
                ),
                const SizedBox(height: 10),
                RoundedProgress(value: total == 0 ? 0 : done / total, background: Colors.white),
                const SizedBox(height: 8),
                Text(
                  done >= total
                      ? 'She finished her maternal care checklist today. Tell her she did great!'
                      : 'Help her finish: water, balanced meals, rest, prenatal care and hygiene.',
                  style: const TextStyle(fontSize: 13, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // B. How can I help Mom today?
        AppCard(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SectionTitle(
                  'How Can I Help Mom Today?',
                  trailing: Text('$tasksDone/${tasks.length}',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13)),
                ),
              ),
              for (var i = 0; i < 4 && i < tasks.length; i++)
                CheckRow(text: tasks[i], checked: app.isChecked('dad-$i'), onChanged: (_) => app.toggleCheck('dad-$i')),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: OutlinedButton(onPressed: () => onOpenTasks(0), child: const Text('View Today\'s Tasks')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Community
        const CommunityPromoCard(
          text: 'Swap tips with other dads and moms, ask questions, and share wins.',
          highlight: 'Dads are asking: “What did you pack in the hospital bag?”',
        ),
        const SizedBox(height: 20),

        // C. Father's learning guide
        const SectionTitle('Father\'s Learning Guide'),
        const SizedBox(height: 10),
        MenuGrid(items: [
          ('Understanding Pregnancy', () => openArticle(context, findArticle('learn-understanding'))),
          ('Supporting Mom', onOpenSupport),
          ('Preparing for Baby', () => openArticle(context, findArticle('learn-preparing'))),
          ('Newborn Care', () => onOpenBaby(0)),
          ('Child Development', () => onOpenBaby(1)),
          ('Responsible Fatherhood', () => openArticle(context, findArticle('learn-fatherhood'))),
        ]),
        const SizedBox(height: 16),

        // D. Baby preparation checklist
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(
                'Baby Preparation Checklist',
                trailing: Text('$prepPct%',
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 18)),
              ),
              const SizedBox(height: 10),
              RoundedProgress(value: prepPct / 100),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final t in ['Baby essentials', 'Clothes & diapers', 'Sleeping area', 'Hospital bag', 'Documents'])
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(999)),
                      child: Text(t,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => onOpenTasks(1),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                child: const Text('Open Checklist'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // E. Reminders
        ReminderCard(reminders: fatherReminders(app.dueDate), isFather: true),
        const SizedBox(height: 16),

        // F. Mom's wellness
        const AppCard(
          color: AppColors.lavender,
          bordered: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mom\'s Wellness',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primaryDark)),
              SizedBox(height: 6),
              Text('“She may need support, patience, and understanding.”',
                  style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic, height: 1.5)),
              SizedBox(height: 8),
              BulletList([
                'Ask what help she needs.',
                'Listen without judgment.',
                'Help her rest.',
                'Be present.',
                'Encourage professional care when needed.',
              ], fontSize: 14),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const DisclaimerText(),
      ],
    );
  }
}