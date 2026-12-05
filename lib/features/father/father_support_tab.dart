import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/sample/guide_data.dart';
import '../../data/services/app_state.dart';
import '../shared/article_screen.dart';

/// Support tab: "How Can I Support Mom?"
class FatherSupportTab extends StatelessWidget {
  const FatherSupportTab({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        PageHeader(title: 'How Can I Support Mom?', onBack: onBack),
        const SizedBox(height: 10),
        const Text(
          'Small, steady actions help her feel cared for. Pick a category to learn more.',
          style: TextStyle(fontSize: 15, height: 1.5, color: AppColors.textMuted),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < supportGuides.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(14),
              onTap: () => openArticle(context, supportGuides[i]),
              child: Row(
                children: [
                  LetterBadge(letter: supportGuides[i].title[0], index: i, size: 44),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(supportGuides[i].title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                        Text(supportGuides[i].subtitle,
                            style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                        if (app.isRead(supportGuides[i].id) || app.isFavorite(supportGuides[i].id))
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Wrap(
                              spacing: 6,
                              children: [
                                if (app.isRead(supportGuides[i].id))
                                  _tag('Read', AppColors.greenBg, AppColors.green),
                                if (app.isFavorite(supportGuides[i].id))
                                  _tag('Favorite', AppColors.lavender, AppColors.primaryDark),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _tag(String t, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
        child: Text(t, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: fg)),
      );
}