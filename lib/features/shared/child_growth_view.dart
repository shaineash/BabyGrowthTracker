import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helpers.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/content_models.dart';
import '../../data/sample/child_growth_data.dart';
import '../../data/services/app_state.dart';

/// "My Child" page after birth: child info, weight/height tracker with a BMI
/// face card, and swipeable age cards with milestones and WHO growth values.
class ChildGrowthView extends StatefulWidget {
  const ChildGrowthView({super.key});

  @override
  State<ChildGrowthView> createState() => _ChildGrowthViewState();
}

class _ChildGrowthViewState extends State<ChildGrowthView> {
  late final PageController _pages;
  late int _page;

  @override
  void initState() {
    super.initState();
    _page = stageForMonths(context.read<AppState>().babyAgeMonths);
    _pages = PageController(initialPage: _page, viewportFraction: 0.92);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goPage(int i) {
    final p = i.clamp(0, childAgeStages.length - 1);
    _pages.animateToPage(p, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final birth = app.user?.babyBirthDate;
    final sex = app.babySex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ---- child info
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(color: AppColors.yellowBg, shape: BoxShape.circle),
                    child: Icon(childAgeStages[stageForMonths(app.babyAgeMonths)].icon,
                        size: 34, color: AppColors.yellowText),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(app.babyName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                        Text(
                          birth == null
                              ? 'Add the birth date in Edit Profile'
                              : 'Born ${DateHelpers.format(birth)} · ${DateHelpers.ageLabel(birth)}',
                          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Boy or girl? (used for the growth reference values)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textMuted)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChipButton(label: 'Boy', selected: sex == 'boy', onTap: () => app.setBabySex('boy')),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChipButton(label: 'Girl', selected: sex == 'girl', onTap: () => app.setBabySex('girl')),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---- growth tracker
        const _GrowthInputCard(),
        const SizedBox(height: 14),
        _BmiCard(entry: app.growthEntries.isEmpty ? null : app.growthEntries.last),
        if (app.growthEntries.isNotEmpty) ...[
          const SizedBox(height: 14),
          const _GrowthHistory(),
        ],
        const SizedBox(height: 20),

        // ---- swipeable age cards
        Row(
          children: [
            const Expanded(child: SectionTitle('Milestones by Age')),
            IconButton(
              tooltip: 'Previous age',
              onPressed: _page > 0 ? () => _goPage(_page - 1) : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            IconButton(
              tooltip: 'Next age',
              onPressed: _page < childAgeStages.length - 1 ? () => _goPage(_page + 1) : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const Text('Swipe left or right to see each age.',
            style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
        const SizedBox(height: 8),
        SizedBox(
          height: 46,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: childAgeStages.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (_, i) => ChoiceChipButton(
              label: childAgeStages[i].label,
              selected: i == _page,
              onTap: () => _goPage(i),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 640,
          child: PageView.builder(
            controller: _pages,
            itemCount: childAgeStages.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _AgeCard(
                stage: childAgeStages[i],
                sex: sex,
                isCurrent: i == stageForMonths(app.babyAgeMonths) && birth != null,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < childAgeStages.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                width: i == _page ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _page ? AppColors.primary : AppColors.inputBorder,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        const DisclaimerText(
          text:
              'Weights and heights are approximate WHO Child Growth Standards values. Milestones follow CDC checklists. Every child grows at their own pace — your pediatrician\'s growth chart is the most accurate.',
        ),
      ],
    );
  }
}

// ======================================================================= Input

class _GrowthInputCard extends StatefulWidget {
  const _GrowthInputCard();

  @override
  State<_GrowthInputCard> createState() => _GrowthInputCardState();
}

class _GrowthInputCardState extends State<_GrowthInputCard> {
  final _weight = TextEditingController();
  final _height = TextEditingController();
  DateTime _date = DateTime.now();
  bool _tried = false;

  @override
  void dispose() {
    _weight.dispose();
    _height.dispose();
    super.dispose();
  }

  double? get _w => double.tryParse(_weight.text.trim().replaceAll(',', '.'));
  double? get _h => double.tryParse(_height.text.trim().replaceAll(',', '.'));

  String? get _wError {
    final w = _w;
    if (w == null) return 'Enter the weight in kg.';
    if (w < 0.5 || w > 60) return 'Enter a weight between 0.5 and 60 kg.';
    return null;
  }

  String? get _hError {
    final h = _h;
    if (h == null) return 'Enter the height in cm.';
    if (h < 30 || h > 150) return 'Enter a height between 30 and 150 cm.';
    return null;
  }

  void _save() {
    final app = context.read<AppState>();
    if (_wError != null || _hError != null) {
      setState(() => _tried = true);
      return;
    }
    app.addGrowthEntry(date: _date, weightKg: _w!, heightCm: _h!);
    _weight.clear();
    _height.clear();
    setState(() {
      _tried = false;
      _date = DateTime.now();
    });
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Measurement saved ✓')));
  }

  @override
  Widget build(BuildContext context) {
    final birth = context.watch<AppState>().user?.babyBirthDate;
    final number = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')), LengthLimitingTextInputFormatter(5)];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('Track Weight & Height'),
          const SizedBox(height: 4),
          const RequiredNote(),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _numberField('Weight', 'kg', _weight, number, _tried ? _wError : null),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _numberField('Height', 'cm', _height, number, _tried ? _hError : null),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DateField(
            label: 'Date measured',
            required: true,
            value: _date,
            firstDate: birth ?? DateTime(DateTime.now().year - 7),
            lastDate: DateTime.now(),
            onChanged: (d) => setState(() => _date = d),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_rounded),
            label: const Text('Save Measurement'),
          ),
        ],
      ),
    );
  }

  Widget _numberField(String label, String unit, TextEditingController c, List<TextInputFormatter> f, String? err) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(TextSpan(
          text: '$label ($unit)',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          children: const [requiredMark],
        )),
        const SizedBox(height: 6),
        TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: f,
          onChanged: (_) {
            if (_tried) setState(() {});
          },
          decoration: InputDecoration(hintText: unit == 'kg' ? 'e.g. 7.5' : 'e.g. 68', suffixText: unit, errorText: err, errorMaxLines: 2),
        ),
      ],
    );
  }
}

// ======================================================================= BMI card

class _BmiCard extends StatelessWidget {
  const _BmiCard({required this.entry});

  final GrowthEntry? entry;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final e = entry;
    final sex = app.babySex;
    final birth = app.user?.babyBirthDate;
    BmiResult? result;
    int months = 0;
    if (e != null && birth != null) {
      months = (e.date.year - birth.year) * 12 + e.date.month - birth.month;
      if (e.date.day < birth.day) months--;
      if (months < 0) months = 0;
      result = childBmi(bmi: e.bmi, months: months, sex: sex.isEmpty ? 'boy' : sex);
    }
    final info = result == null ? null : bmiInfo[result.level]!;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('Body Mass Index (BMI)'),
          const SizedBox(height: 10),
          if (e == null)
            const Text('Save a weight and height above to see your child\'s BMI result.',
                style: TextStyle(fontSize: 14, color: AppColors.textMuted, height: 1.5))
          else if (birth == null)
            const Text('Add your child\'s birth date in Edit Profile to compare the BMI with children of the same age.',
                style: TextStyle(fontSize: 14, color: AppColors.textMuted, height: 1.5))
          else ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: info!.bg, borderRadius: BorderRadius.circular(18)),
              child: Row(
                children: [
                  Icon(info.icon, size: 64, color: info.color, semanticLabel: '${info.face} face'),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(info.label, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: info.color)),
                        Text('BMI ${result!.bmi.toStringAsFixed(1)} · ${e.weightKg} kg · ${e.heightCm} cm',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                        Text('Measured ${DateHelpers.format(e.date)} (age ${months ~/ 12 > 0 ? '${months ~/ 12}y ' : ''}${months % 12}m)',
                            style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(info.childText, style: const TextStyle(fontSize: 14, height: 1.5)),
            const SizedBox(height: 4),
            Text(result.explanation, style: const TextStyle(fontSize: 12, height: 1.45, color: AppColors.textMuted)),
            if (sex.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text('Tip: choose Boy or Girl above for a more accurate result.',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primary)),
              ),
          ],
          const SizedBox(height: 14),
          const Text('What the faces mean (children)',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          for (final level in bmiLegendOrder) _legendRow(bmiInfo[level]!, bmiInfo[level]!.childText, level == result?.level),
          const SizedBox(height: 4),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text('BMI for adults (Mom & Dad)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.primary)),
              children: [
                for (final level in bmiLegendOrder) _legendRow(bmiInfo[level]!, bmiInfo[level]!.adultText, false),
                const Padding(
                  padding: EdgeInsets.only(top: 4, bottom: 8),
                  child: Text(
                    'These adult numbers do not apply to babies and children — a child\'s BMI is always compared with other children of the same age and sex.',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
          const Text('Sources: WHO Child Growth Standards; CDC — About BMI; NIH/NHLBI adult BMI categories.',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _legendRow(BmiInfo i, String text, bool highlight) => Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: highlight ? i.bg : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: highlight ? i.color : AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(i.icon, color: i.color, size: 28, semanticLabel: '${i.face} face'),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${i.label}: ', style: TextStyle(fontWeight: FontWeight.w900, color: i.color)),
                    TextSpan(text: text),
                  ],
                ),
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
            ),
          ],
        ),
      );
}

// ======================================================================= History

class _GrowthHistory extends StatelessWidget {
  const _GrowthHistory();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final list = app.growthEntries.reversed.toList();
    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: SectionTitle('Measurement History')),
          for (final e in list)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: const Icon(Icons.monitor_weight_outlined, color: AppColors.primary),
              title: Text('${e.weightKg} kg · ${e.heightCm} cm',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              subtitle: Text('${DateHelpers.format(e.date)} · BMI ${e.bmi.toStringAsFixed(1)}'),
              trailing: IconButton(
                tooltip: 'Delete measurement',
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete this measurement?'),
                      content: Text('${e.weightKg} kg · ${e.heightCm} cm on ${DateHelpers.format(e.date)} will be removed.'),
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
                  if (ok == true) app.removeGrowthEntry(e);
                },
              ),
            ),
        ],
      ),
    );
  }
}

// ======================================================================= Age card

class _AgeCard extends StatelessWidget {
  const _AgeCard({required this.stage, required this.sex, required this.isCurrent});

  final ChildAgeStage stage;
  final String sex;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final s = sex.isEmpty ? 'boy' : sex;
    final (w, h) = stage.median(s);
    final key = 'cms${stage.months}';
    final done = app.checkedCount(key, stage.milestones.length);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: isCurrent ? AppColors.primary : AppColors.border, width: isCurrent ? 2 : 1),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(color: AppColors.lavender, shape: BoxShape.circle),
                  child: Icon(stage.icon, size: 40, color: AppColors.primaryDark),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(stage.label, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                      if (isCurrent)
                        const Text('Your child\'s age now',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.green)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _stat('Weight', '$w kg', stage.weightRange(s), Icons.monitor_weight_outlined)),
                const SizedBox(width: 8),
                Expanded(child: _stat(stage.months < 24 ? 'Length' : 'Height', '$h cm', stage.heightRange(s), Icons.height_rounded)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('Typical for a ${s == 'girl' ? 'girl' : 'boy'} (WHO median and normal range)',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(
                  child: Text('Milestones', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                ),
                Text('$done of ${stage.milestones.length} seen',
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13)),
              ],
            ),
            for (var i = 0; i < stage.milestones.length; i++)
              CheckRow(
                text: stage.milestones[i],
                checked: app.isChecked('$key-$i'),
                onChanged: (_) => app.toggleCheck('$key-$i'),
              ),
            const SizedBox(height: 8),
            const CardLabel('You may also notice', color: AppColors.green),
            const SizedBox(height: 4),
            BulletList(stage.notice, fontSize: 14),
            const SizedBox(height: 8),
            const CardLabel('Talk to the pediatrician if', color: AppColors.error),
            const SizedBox(height: 4),
            BulletList(stage.askDoctor, fontSize: 14),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value, String range, IconData icon) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, size: 18, color: AppColors.primaryDark),
              const SizedBox(width: 4),
              Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
            ]),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            Text(range, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          ],
        ),
      );
}