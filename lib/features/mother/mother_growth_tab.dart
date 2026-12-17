import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helpers.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/baby_size_illustration.dart';
import '../../data/sample/pregnancy_data.dart';
import '../../data/services/app_state.dart';
import '../shared/baby_development_screen.dart';
import '../shared/child_growth_view.dart';

/// Growth tab: "My Pregnancy Journey" and "My Child's Growth".
class MotherGrowthTab extends StatefulWidget {
  const MotherGrowthTab({super.key, required this.mode, required this.onModeChanged, required this.onBack});

  final int mode; // 0 pregnancy, 1 child
  final ValueChanged<int> onModeChanged;
  final VoidCallback onBack;

  @override
  State<MotherGrowthTab> createState() => _MotherGrowthTabState();
}

class _MotherGrowthTabState extends State<MotherGrowthTab> {
  int? _stage;

  @override
  Widget build(BuildContext context) {
    final born = !(context.watch<AppState>().user?.isPregnant ?? true);
    if (born) {
      // After birth: only "My Child" (no pregnancy content).
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          PageHeader(title: 'My Child\'s Growth', onBack: widget.onBack),
          const SizedBox(height: 16),
          const ChildGrowthView(),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        PageHeader(
          title: widget.mode == 0 ? 'My Pregnancy Journey' : 'My Child\'s Growth',
          onBack: widget.onBack,
        ),
        const SizedBox(height: 16),
        PillSegment(labels: const ['Pregnancy', 'My Child'], selected: widget.mode, onChanged: widget.onModeChanged),
        const SizedBox(height: 16),
        if (widget.mode == 0) _pregnancy(context) else _child(context),
      ],
    );
  }

  // ------------------------------------------------------------------ Pregnancy

  Widget _pregnancy(BuildContext context) {
    final app = context.watch<AppState>();
    final week = app.pregnancyWeek;
    final wk = weekInfo(week);
    final tri = DateHelpers.trimester(week);
    final bookmarkKey = 'week-$week';
    final bookmarked = app.isBookmarked(bookmarkKey);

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
                    child: Text('Week $week', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                  ),
                  Text(DateHelpers.trimesterLabel(week),
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 10),
              RoundedProgress(value: week / 40),
              const SizedBox(height: 10),
              Text.rich(TextSpan(
                text: 'Estimated due date: ',
                style: const TextStyle(color: AppColors.textMuted),
                children: [
                  TextSpan(
                    text: DateHelpers.format(app.dueDate),
                    style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w800),
                  ),
                ],
              )),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final t in const [(1, 'First', 1), (2, 'Second', 14), (3, 'Third', 28)])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: ChoiceChipButton(
                          label: t.$2,
                          selected: tri == t.$1,
                          onTap: () => app.setPregnancyWeek(t.$3),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              const Text('Pregnancy week timeline (1–40)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textMuted)),
              Slider(
                value: week.toDouble(),
                min: 1,
                max: 40,
                divisions: 39,
                label: 'Week $week',
                onChanged: (v) => app.setPregnancyWeek(v.round()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(20)),
          child: Column(
            children: [
              BabySizeIllustration(week: wk, size: 170, showLabel: true, labelColor: AppColors.text),
              const SizedBox(height: 4),
              Text(wk.size, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _infoCard('Baby\'s Development', wk.baby, AppColors.primary),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => openBabyDevelopment(context, week: week),
          icon: const Icon(Icons.calendar_view_week_rounded),
          label: const Text('See all 40 weeks'),
        ),
        const SizedBox(height: 10),
        _infoCard('What Mom May Experience', wk.mom, AppColors.green),
        const SizedBox(height: 10),
        AppCard(
          color: AppColors.yellowBg,
          bordered: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CardLabel('What Mom Can Do', color: AppColors.yellowText),
              const SizedBox(height: 8),
              BulletList([
                wk.tip,
                'Keep up healthy habits and get enough rest.',
                'Ask your healthcare provider about any concerns.',
              ]),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: week > 1 ? () => app.setPregnancyWeek(week - 1) : null,
                child: const Text('Previous Week'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.outlined(
              tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark this week',
              onPressed: () => app.toggleBookmark(bookmarkKey),
              icon: Icon(bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: AppColors.primary),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: week < 40 ? () => app.setPregnancyWeek(week + 1) : null,
                style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
                child: const Text('Next Week'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _infoCard(String label, String text, Color color) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardLabel(label, color: color),
            const SizedBox(height: 6),
            Text(text, style: const TextStyle(fontSize: 15, height: 1.5)),
          ],
        ),
      );

  // ------------------------------------------------------------------ Child

  Widget _child(BuildContext context) {
    final app = context.watch<AppState>();
    final birth = app.user?.babyBirthDate;
    final stageIndex = _stage ?? (birth == null ? 0 : DateHelpers.stageIndex(birth));
    final st = devStages[stageIndex];
    final done = app.checkedCount('ms$stageIndex', st.milestones.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.yellowBg,
                child: Text(app.babyName[0],
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.yellowText)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(app.babyName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    Text(
                      birth == null
                          ? 'Birth date not set · ${st.age}'
                          : 'Born ${DateHelpers.format(birth)} · ${DateHelpers.ageLabel(birth)}',
                      style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                    Text(st.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primary)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var i = 0; i < devStages.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: ChoiceChipButton(
                    label: devStages[i].shortName,
                    selected: i == stageIndex,
                    onTap: () => setState(() => _stage = i),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SectionTitle(
                  'Milestones',
                  trailing: Text('$done of ${st.milestones.length} seen',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13)),
                ),
              ),
              for (var i = 0; i < st.milestones.length; i++)
                CheckRow(
                  text: st.milestones[i],
                  checked: app.isChecked('ms$stageIndex-$i'),
                  onChanged: (_) => app.toggleCheck('ms$stageIndex-$i'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _listCard('Suggested Activities', st.activities, AppColors.lavender, AppColors.primaryDark),
        const SizedBox(height: 12),
        _listCard('Nutrition', st.nutrition, AppColors.yellowBg, AppColors.yellowText),
        const SizedBox(height: 12),
        _listCard('Parenting Tips', st.tips, Colors.white, AppColors.green),
        const SizedBox(height: 12),
        const DisclaimerText(
          text:
              'Milestones are general guides, not medical diagnoses. Every child grows at their own pace — ask your pediatrician if you have concerns.',
        ),
      ],
    );
  }

  Widget _listCard(String title, List<String> items, Color bg, Color fg) => AppCard(
        color: bg,
        bordered: bg == Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardLabel(title, color: fg),
            const SizedBox(height: 8),
            BulletList(items),
          ],
        ),
      );
}