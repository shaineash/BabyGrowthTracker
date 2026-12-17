import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/content_models.dart';
import '../../data/sample/child_wellness_data.dart';
import '../../data/sample/guide_data.dart';
import '../../data/services/app_state.dart';
import '../shared/article_screen.dart';
import '../shared/recipes.dart';

/// Guide tab: Mom Care · Baby Care · Recipe, with search.
class MotherGuideTab extends StatefulWidget {
  const MotherGuideTab({super.key, required this.tab, required this.onTabChanged, required this.onBack});

  final int tab; // 0 Mom Care, 1 Baby Care, 2 Recipe
  final ValueChanged<int> onTabChanged;
  final VoidCallback onBack;

  @override
  State<MotherGuideTab> createState() => _MotherGuideTabState();
}

class _MotherGuideTabState extends State<MotherGuideTab> {
  final _search = TextEditingController();
  int? _babyGroup; // Baby Care: 0 infancy, 1 toddler, 2 early childhood

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final q = _search.text.trim().toLowerCase();
    final pregnant = app.user?.isPregnant ?? true;
    final titles = [
      pregnant ? 'Taking Care of Mom' : 'Taking Care of Yourself',
      'Learn How to Care for Your Baby',
      'Healthy Recipes',
    ];
    final babyGroup = _babyGroup ?? (pregnant ? 0 : childGroupOf(app.babyAgeMonths));

    // Mom Care: pregnancy guides before birth, postpartum self-care after birth.
    final List<GuideArticle> source = widget.tab == 0
        ? (pregnant ? momCareGuides : postpartumGuides)
        : babyCareByGroup[babyGroup];
    final topics = source.where((a) => q.isEmpty || '${a.title} ${a.subtitle}'.toLowerCase().contains(q)).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        PageHeader(title: titles[widget.tab], onBack: widget.onBack),
        const SizedBox(height: 16),
        PillSegment(
          labels: const ['Mom Care', 'Baby Care', 'Recipe'],
          selected: widget.tab,
          onChanged: widget.onTabChanged,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: widget.tab == 2 ? 'Search recipes' : 'Search topics',
            prefixIcon: const Icon(Icons.search_rounded),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
        const SizedBox(height: 14),
        if (widget.tab == 1) ...[
          Row(
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: ChoiceChipButton(
                      label: childGroupShort[i],
                      selected: babyGroup == i,
                      onTap: () => setState(() => _babyGroup = i),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(childGroupNames[babyGroup],
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textMuted)),
          const SizedBox(height: 10),
        ],
        if (widget.tab == 2)
          RecipeList(query: _search.text)
        else ...[
          for (var i = 0; i < topics.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TopicTile(
                title: topics[i].title,
                subtitle: topics[i].subtitle,
                index: i,
                onTap: () => openArticle(context, topics[i]),
                trailing: app.isBookmarked(topics[i].id)
                    ? const Icon(Icons.bookmark_rounded, color: AppColors.primary)
                    : null,
              ),
            ),
          if (topics.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('No topics match “${_search.text}”.',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 15)),
              ),
            ),
        ],
      ],
    );
  }
}