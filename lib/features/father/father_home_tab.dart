import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/sample/checklist_data.dart';
import '../../data/sample/child_wellness_data.dart';
import '../../data/sample/father_learning_data.dart';
import '../../data/sample/pregnancy_data.dart';
import '../../data/sample/wellness_data.dart';
import '../../data/services/app_state.dart';
import '../shared/baby_development_screen.dart';
import '../shared/guide_topic_screen.dart';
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

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final user = app.user;
    final pregnant = user?.isPregnant ?? true;
    final name = (user?.greetingName.isNotEmpty ?? false) ? user!.greetingName : 'Dad';
    final wk = weekInfo(app.pregnancyWeek);
    final tasks = [...dadDailyTasks, ...app.customDailyTasks];
    final tasksDone = app.checkedCount('dad', tasks.length);
    final (prepTotal, prepDone) = app.prepProgress;
    final prepPct = prepTotal == 0 ? 0 : (prepDone / prepTotal * 100).round();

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
            onButton: () => openBabyDevelopment(context, forFather: true),
            babyLine: '${wk.size} — ${wk.stage}',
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
                      ? 'She finished her care checklist today. Tell her she did great!'
                      : pregnant
                          ? 'Help her finish: water, balanced meals, rest, prenatal care and hygiene.'
                          : 'Help her finish: feeding baby, play time, meals and water, rest and hygiene.',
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
                child: OutlinedButton(onPressed: () => onOpenTasks(0), child: const Text('View Tasks')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // C. Baby preparation checklist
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
                  for (final t in app.prepGroups.map((g) => g.title))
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

        // Community
        const CommunityPromoCard(
          text: 'Swap tips with other dads and moms, ask questions, and share wins.',
          highlight: 'Dads are asking: “What did you pack in the hospital bag?”',
        ),
        const SizedBox(height: 20),

        // D. Father's learning guide
        const SectionTitle('Father\'s Learning Guide'),
        const SizedBox(height: 10),
        MenuGrid(items: [
          ('Understanding Pregnancy', () => openGuideTopic(context, understandingPregnancy(app.pregnancyWeek))),
          ('Supporting Mom', () => openGuideTopic(context, supportingMomTopic)),
          ('Preparing for Baby', () => openGuideTopic(context, preparingForBabyTopic)),
          ('Newborn Care', () => openGuideTopic(context, newbornCareTopic)),
          ('Child Development', () => openGuideTopic(context, childDevelopmentTopic)),
          ('Responsible Fatherhood', () => openGuideTopic(context, responsibleFatherhoodTopic)),
        ]),
        const SizedBox(height: 16),

        // E. Reminders
        const ReminderCard(isFather: true),
        const SizedBox(height: 16),

        // F. Mom's wellness
        AppCard(
          color: AppColors.lavender,
          bordered: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(pregnant ? 'Mom\'s Wellness' : 'Child Wellness',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primaryDark)),
              const SizedBox(height: 6),
              Text(
                pregnant
                    ? 'See what Mom needs at week ${app.pregnancyWeek} — food, sleep, feelings, body changes and checkups.'
                    : 'Care tips for ${app.babyName} at this age (${childGroupNames[childGroupOf(app.babyAgeMonths)]}).',
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 10),
              MenuGrid(items: [
                if (pregnant)
                  for (final id in wellnessIds) (wellnessTitles[id]!, () => openWellness(context, id))
                else
                  for (final id in childWellnessIds) (childWellnessTitles[id]!, () => openChildWellness(context, id)),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const DisclaimerText(),
      ],
    );
  }
}