import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/content_models.dart';
import '../../data/sample/recipe_data.dart';

/// Recipe list grouped into "For Baby" and "For Mom".
/// Used inside the Mother's Guide tab and the Father's Baby tab.
class RecipeList extends StatelessWidget {
  const RecipeList({super.key, this.query = ''});

  final String query;

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    bool matches(Recipe r) => q.isEmpty || '${r.title} ${r.description}'.toLowerCase().contains(q);

    final groups = [
      ('For Baby', recipes.where((r) => r.forBaby && matches(r)).toList()),
      ('For Mom', recipes.where((r) => !r.forBaby && matches(r)).toList()),
    ].where((g) => g.$2.isNotEmpty).toList();

    if (groups.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text('No recipes match your search.', style: TextStyle(color: AppColors.textMuted, fontSize: 15)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final g in groups) ...[
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 10),
            child: Text(g.$1, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          ),
          for (final r in g.$2)
            Padding(padding: const EdgeInsets.only(bottom: 10), child: _RecipeCard(recipe: r)),
        ],
      ],
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final r = recipe;
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: r))),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: r.color, borderRadius: BorderRadius.circular(16)),
            child: Text(r.title[0],
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(r.description, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.textMuted)),
                const SizedBox(height: 6),
                Wrap(spacing: 6, children: [_tag(r.age), _tag(r.time)]),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }

  Widget _tag(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(999)),
        child: Text(t, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
      );
}

/// Recipe page: Ingredients list + Instructions.
class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final r = recipe;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            const PageHeader(title: 'Recipe'),
            const SizedBox(height: 16),
            IllustrationPlaceholder(label: 'Photo: ${r.title}', color: r.color),
            const SizedBox(height: 16),
            Text(r.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, height: 1.2)),
            const SizedBox(height: 6),
            Text(r.description, style: const TextStyle(fontSize: 15, height: 1.55, color: AppColors.textMuted)),
            const SizedBox(height: 12),
            Row(
              children: [
                _meta('For', r.age),
                const SizedBox(width: 8),
                _meta('Time', r.time),
                const SizedBox(width: 8),
                _meta('Makes', r.serves),
              ],
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ingredients', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  for (final i in r.ingredients)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('•  ', style: TextStyle(fontSize: 15, height: 1.45)),
                          Expanded(
                            child: Text.rich(
                              TextSpan(children: [
                                TextSpan(text: '${i.qty} ', style: const TextStyle(fontWeight: FontWeight.w800)),
                                TextSpan(text: i.item),
                              ]),
                              style: const TextStyle(fontSize: 15, height: 1.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Instructions', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  NumberedSteps(r.steps),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const DisclaimerText(
              text: 'Educational information only. Ask your pediatrician before starting solid foods and about allergies.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _meta(String label, String value) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textMuted)),
              Text(value,
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      );
}