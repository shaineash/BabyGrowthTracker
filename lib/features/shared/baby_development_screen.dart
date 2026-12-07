import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helpers.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/baby_size_illustration.dart';
import '../../data/sample/pregnancy_data.dart';
import '../../data/services/app_state.dart';

/// Opens the week-by-week baby development guide (weeks 1–40).
void openBabyDevelopment(BuildContext context, {int? week, bool forFather = false}) {
  Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => BabyDevelopmentScreen(initialWeek: week, forFather: forFather)));
}

/// "Read More": what the baby develops in each of the 40 weeks, with a drawn
/// size picture. Opens on the current week; any week can be browsed.
class BabyDevelopmentScreen extends StatefulWidget {
  const BabyDevelopmentScreen({super.key, this.initialWeek, this.forFather = false});

  final int? initialWeek;

  /// Adds a "How Dad can help this week" card.
  final bool forFather;

  @override
  State<BabyDevelopmentScreen> createState() => _BabyDevelopmentScreenState();
}

class _BabyDevelopmentScreenState extends State<BabyDevelopmentScreen> {
  late int _week;
  final _chips = ScrollController();
  final _page = ScrollController();

  @override
  void initState() {
    super.initState();
    _week = (widget.initialWeek ?? context.read<AppState>().pregnancyWeek).clamp(1, 40);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToChip());
  }

  @override
  void dispose() {
    _chips.dispose();
    _page.dispose();
    super.dispose();
  }

  void _scrollToChip() {
    if (!_chips.hasClients) return;
    final target = ((_week - 3) * 58.0).clamp(0.0, _chips.position.maxScrollExtent);
    _chips.animateTo(target, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  void _go(int week) {
    setState(() => _week = week.clamp(1, 40));
    _scrollToChip();
  }

  @override
  Widget build(BuildContext context) {
    final current = context.watch<AppState>().pregnancyWeek;
    final wk = weekInfo(_week);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          controller: _page,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            const PageHeader(title: 'Baby\'s Development'),
            const SizedBox(height: 4),
            const Text('What your baby develops, week by week (1–40)',
                style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
            const SizedBox(height: 14),
            SizedBox(
              height: 46,
              child: ListView.builder(
                controller: _chips,
                scrollDirection: Axis.horizontal,
                itemCount: 40,
                itemBuilder: (_, i) {
                  final w = i + 1;
                  final selected = w == _week;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => _go(w),
                      child: Container(
                        width: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: w == current ? AppColors.primary : AppColors.border, width: 2),
                        ),
                        child: Text('$w',
                            style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: selected ? Colors.white : AppColors.text)),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Week $_week',
                            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                      ),
                      Text(DateHelpers.trimesterLabel(_week),
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  if (_week == current)
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('This is your current week',
                          style: TextStyle(fontSize: 13, color: AppColors.green, fontWeight: FontWeight.w800)),
                    ),
                  const SizedBox(height: 12),
                  BabySizeIllustration(
                    week: wk,
                    size: 180,
                    background: AppColors.lavender,
                    showLabel: true,
                    labelColor: AppColors.text,
                  ),
                  const SizedBox(height: 6),
                  Text(wk.size,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(999)),
                    child: Text('Milestone: ${wk.stage}',
                        style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _section('What baby is developing', wk.baby, AppColors.primary, Icons.child_care_rounded),
            const SizedBox(height: 10),
            _section('What mom may feel', wk.mom, AppColors.green, Icons.favorite_border_rounded),
            const SizedBox(height: 10),
            _section('Tip for this week', wk.tip, AppColors.yellowText, Icons.lightbulb_outline_rounded,
                bg: AppColors.yellowBg),
            if (widget.forFather) ...[
              const SizedBox(height: 10),
              AppCard(
                color: AppColors.lavender,
                bordered: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CardLabel('How you can help this week', color: AppColors.primaryDark),
                    const SizedBox(height: 8),
                    BulletList(dadHelpForWeek(_week), fontSize: 14),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _week > 1 ? () => _go(_week - 1) : null,
                    child: const Text('Previous Week'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _week < 40 ? () => _go(_week + 1) : null,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
                    child: const Text('Next Week'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const SectionTitle('All 40 weeks at a glance'),
            const SizedBox(height: 8),
            for (final tri in const [
              (1, 'First trimester · weeks 1–13', 1, 13),
              (2, 'Second trimester · weeks 14–27', 14, 27),
              (3, 'Third trimester · weeks 28–40', 28, 40),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding: EdgeInsets.zero,
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      initiallyExpanded: DateHelpers.trimester(_week) == tri.$1,
                      title: Text(tri.$2, style: const TextStyle(fontWeight: FontWeight.w900)),
                      children: [
                        for (var w = tri.$3; w <= tri.$4; w++)
                          ListTile(
                            onTap: () {
                              _go(w);
                              _page.animateTo(0, duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
                            },
                            leading: BabySizeIllustration(week: weekInfo(w), size: 44, background: AppColors.lavender),
                            title: Text('Week $w · ${weekInfo(w).stage}',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: w == _week ? AppColors.primary : AppColors.text)),
                            subtitle: Text(weekInfo(w).baby, maxLines: 2, overflow: TextOverflow.ellipsis),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            const DisclaimerText(
              text:
                  'Sizes and weights are approximate averages (ACOG, NHS, Mayo Clinic). Length is measured crown-to-rump until week 19 and head-to-heel from week 20. Every baby grows at their own pace — your ultrasound and provider give the most accurate picture.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, String text, Color color, IconData icon, {Color bg = Colors.white}) => AppCard(
        color: bg,
        bordered: bg == Colors.white,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CardLabel(title, color: color),
                  const SizedBox(height: 6),
                  Text(text, style: const TextStyle(fontSize: 15, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      );
}