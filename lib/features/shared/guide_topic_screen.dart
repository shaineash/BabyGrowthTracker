import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helpers.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/content_models.dart';
import '../../data/models/user_profile.dart';
import '../../data/sample/child_wellness_data.dart';
import '../../data/sample/wellness_data.dart';
import '../../data/services/app_state.dart';

/// Opens a fixed guide page (father learning guides, info pages).
void openGuideTopic(BuildContext context, GuideTopic topic) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => GuideTopicScreen(topic: topic)));
}

/// Opens a Mother's Wellness page that follows the pregnancy week.
void openWellness(BuildContext context, String id) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => WellnessScreen(id: id)));
}

/// Opens a Child Wellness page that follows the child's age group.
void openChildWellness(BuildContext context, String id) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChildWellnessScreen(id: id)));
}

/// Child Wellness page (after birth). Content follows the child's age group;
/// the other age groups can be previewed with the chips.
class ChildWellnessScreen extends StatefulWidget {
  const ChildWellnessScreen({super.key, required this.id});

  final String id;

  @override
  State<ChildWellnessScreen> createState() => _ChildWellnessScreenState();
}

class _ChildWellnessScreenState extends State<ChildWellnessScreen> {
  int? _preview;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final current = childGroupOf(app.babyAgeMonths);
    final group = _preview ?? current;
    final topic = childWellnessTopic(widget.id, group);
    final birth = app.user?.babyBirthDate;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            PageHeader(title: topic.title),
            const SizedBox(height: 4),
            Text(
              birth == null
                  ? 'For ${app.babyName} · ${childGroupNames[current]}'
                  : 'For ${app.babyName} (${DateHelpers.ageLabel(birth)}) · ${childGroupNames[current]}',
              style: const TextStyle(fontSize: 14, color: AppColors.textMuted, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: ChoiceChipButton(
                        label: '${childGroupShort[i]}${i == current ? ' · now' : ''}',
                        selected: group == i,
                        onTap: () => setState(() => _preview = i),
                      ),
                    ),
                  ),
              ],
            ),
            if (group != current)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('Previewing ${childGroupNames[group]}',
                    style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w800)),
              ),
            const SizedBox(height: 12),
            GuideTopicBody(topic: topic),
          ],
        ),
      ),
    );
  }
}

/// Simple page for a [GuideTopic].
class GuideTopicScreen extends StatelessWidget {
  const GuideTopicScreen({super.key, required this.topic});

  final GuideTopic topic;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            PageHeader(title: topic.title),
            if (topic.subtitle.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(topic.subtitle, style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
            ],
            const SizedBox(height: 14),
            GuideTopicBody(topic: topic),
          ],
        ),
      ),
    );
  }
}

/// Intro, sections and sources of a [GuideTopic].
class GuideTopicBody extends StatelessWidget {
  const GuideTopicBody({super.key, required this.topic, this.afterIntro});

  final GuideTopic topic;

  /// Optional widget placed right after the intro (e.g. condition picker).
  final Widget? afterIntro;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          color: AppColors.lavender,
          bordered: false,
          child: Text(topic.intro, style: const TextStyle(fontSize: 15, height: 1.55)),
        ),
        if (afterIntro != null) ...[const SizedBox(height: 12), afterIntro!],
        for (final s in topic.sections)
          if (s.items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: GuideSectionCard(section: s),
            ),
        if (topic.sources.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text('Sources', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.textMuted)),
          const SizedBox(height: 4),
          for (final src in topic.sources)
            Text('• $src', style: const TextStyle(fontSize: 12, height: 1.5, color: AppColors.textMuted)),
        ],
        const SizedBox(height: 12),
        const DisclaimerText(),
      ],
    );
  }
}

/// One coloured section card.
class GuideSectionCard extends StatelessWidget {
  const GuideSectionCard({super.key, required this.section});

  final GuideSection section;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, IconData icon) = switch (section.tone) {
      GuideTone.doThis => (AppColors.greenBg, AppColors.green, Icons.check_circle_outline_rounded),
      GuideTone.avoid => (AppColors.errorBg, AppColors.error, Icons.block_rounded),
      GuideTone.warning => (AppColors.yellowBg, AppColors.yellowText, Icons.warning_amber_rounded),
      GuideTone.product => (AppColors.blueBg, AppColors.blue, Icons.shopping_bag_outlined),
      GuideTone.info => (Colors.white, AppColors.primary, Icons.info_outline_rounded),
    };
    return AppCard(
      color: bg,
      bordered: bg == Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: fg, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(section.title,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: fg, height: 1.3)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          BulletList(section.items, fontSize: 14.5),
          if (section.note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(section.note, style: const TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.5)),
          ],
        ],
      ),
    );
  }
}

/// Mother's Wellness page: content follows the current week (Mom's own,
/// or the linked Mom's week for Dad). Other trimesters can be previewed.
class WellnessScreen extends StatefulWidget {
  const WellnessScreen({super.key, required this.id});

  final String id;

  @override
  State<WellnessScreen> createState() => _WellnessScreenState();
}

class _WellnessScreenState extends State<WellnessScreen> {
  int? _previewTri;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final isFather = app.user?.role == ParentRole.father;
    final week = app.pregnancyWeek;
    final currentTri = trimesterOf(week);
    final tri = _previewTri ?? currentTri;
    final shownWeek = tri == currentTri ? week : const [0, 7, 20, 34][tri];
    final topic = wellnessTopic(widget.id, shownWeek, conditions: app.healthConditions);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            PageHeader(title: topic.title),
            const SizedBox(height: 4),
            Text(
              isFather
                  ? 'For Mom at week $week · ${trimesterName(currentTri)}'
                  : 'For you at week $week · ${trimesterName(currentTri)}',
              style: const TextStyle(fontSize: 14, color: AppColors.textMuted, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final t in const [1, 2, 3])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: ChoiceChipButton(
                        label: '${const ['', '1st', '2nd', '3rd'][t]}${t == currentTri ? ' · now' : ''}',
                        selected: tri == t,
                        onTap: () => setState(() => _previewTri = t),
                      ),
                    ),
                  ),
              ],
            ),
            if (tri != currentTri)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('Previewing the ${trimesterName(tri).toLowerCase()}',
                    style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w800)),
              ),
            const SizedBox(height: 12),
            GuideTopicBody(
              topic: topic,
              afterIntro: widget.id == 'lifestyle' ? _ConditionPicker(readOnly: isFather) : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// "Do you have any of these?" chips for Healthy Lifestyle.
class _ConditionPicker extends StatelessWidget {
  const _ConditionPicker({required this.readOnly});

  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final selected = app.healthConditions.toSet();
    final none = selected.isEmpty || selected.contains('none');

    void toggle(String id) {
      final next = {...selected}..remove('none');
      if (id == 'none') {
        app.setHealthConditions(const ['none']);
        return;
      }
      if (!next.remove(id)) next.add(id);
      app.setHealthConditions(next.toList());
    }

    Widget chip(String id, String label, bool on) => FilterChip(
          label: Text(label),
          selected: on,
          onSelected: readOnly ? null : (_) => toggle(id),
          selectedColor: AppColors.lavender,
          checkmarkColor: AppColors.primaryDark,
          labelStyle: TextStyle(
              fontWeight: FontWeight.w700, color: on ? AppColors.primaryDark : AppColors.text, fontSize: 13),
        );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            readOnly ? 'Mom\'s health conditions' : 'Do you have any of these conditions?',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            readOnly
                ? 'Mom chooses these in her app. The advice below is filtered for her.'
                : 'Choose all that apply. Only lifestyle advice allowed for these conditions will be shown. Saved to your profile.',
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.4),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in healthConditions) chip(c.id, c.label, selected.contains(c.id)),
              chip('none', 'None of these', none),
            ],
          ),
        ],
      ),
    );
  }
}