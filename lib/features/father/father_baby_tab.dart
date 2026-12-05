import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helpers.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/sample/guide_data.dart';
import '../../data/sample/pregnancy_data.dart';
import '../../data/services/app_state.dart';
import '../shared/article_screen.dart';
import '../shared/recipes.dart';

/// Baby tab: Newborn Care · Growing (child development) · Recipe.
class FatherBabyTab extends StatefulWidget {
  const FatherBabyTab({super.key, required this.mode, required this.onModeChanged, required this.onBack});

  final int mode;
  final ValueChanged<int> onModeChanged;
  final VoidCallback onBack;

  @override
  State<FatherBabyTab> createState() => _FatherBabyTabState();
}

class _FatherBabyTabState extends State<FatherBabyTab> {
  int? _stage;

  @override
  Widget build(BuildContext context) {
    const titles = ['Learn to Care for Your Baby', 'Growing Together', 'Healthy Recipes'];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        PageHeader(title: titles[widget.mode], onBack: widget.onBack),
        const SizedBox(height: 16),
        PillSegment(
          labels: const ['Newborn Care', 'Growing', 'Recipe'],
          selected: widget.mode,
          onChanged: widget.onModeChanged,
        ),
        const SizedBox(height: 14),
        if (widget.mode == 0) _newborn(context),
        if (widget.mode == 1) _growing(context),
        if (widget.mode == 2) const RecipeList(),
      ],
    );
  }

  Widget _newborn(BuildContext context) {
    final app = context.watch<AppState>();
    final learned = app.learnedCount(newbornGuides.map((g) => g.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('$learned of ${newbornGuides.length} guides learned',
            style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
        const SizedBox(height: 10),
        for (var i = 0; i < newbornGuides.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TopicTile(
              title: newbornGuides[i].title,
              index: i,
              onTap: () => openArticle(context, newbornGuides[i]),
              trailing: app.isLearned(newbornGuides[i].id)
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(999)),
                      child: const Text('Learned',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.green)),
                    )
                  : null,
            ),
          ),
      ],
    );
  }

  Widget _growing(BuildContext context) {
    final app = context.watch<AppState>();
    final birth = app.user?.babyBirthDate;
    final stageIndex = _stage ?? (birth == null ? 0 : DateHelpers.stageIndex(birth));
    final st = devStages[stageIndex];
    final done = app.checkedCount('fact$stageIndex', st.fatherActivities.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
          color: AppColors.deepPurple,
          bordered: false,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(st.age, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
              Text(st.name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(st.info, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SectionTitle(
                  'Father–child activities',
                  trailing: Text('$done done',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13)),
                ),
              ),
              for (var i = 0; i < st.fatherActivities.length; i++)
                Row(
                  children: [
                    Expanded(
                      child: CheckRow(
                        text: st.fatherActivities[i],
                        checked: app.isChecked('fact$stageIndex-$i'),
                        onChanged: (_) => app.toggleCheck('fact$stageIndex-$i'),
                      ),
                    ),
                    IconButton(
                      tooltip: app.isFavorite('fact$stageIndex-$i') ? 'Remove from favorites' : 'Add to favorites',
                      onPressed: () => app.toggleFavorite('fact$stageIndex-$i'),
                      icon: Icon(
                        app.isFavorite('fact$stageIndex-$i') ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CardLabel('Milestones to watch for'),
              const SizedBox(height: 8),
              BulletList(st.milestones),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const DisclaimerText(
          text: 'Milestones are general guides, not medical diagnoses. Ask your pediatrician if you have concerns.',
        ),
      ],
    );
  }
}