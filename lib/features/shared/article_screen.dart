import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/content_models.dart';
import '../../data/services/app_state.dart';

/// Opens any guide/article.
void openArticle(BuildContext context, GuideArticle article) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => ArticleScreen(article: article)));
}

/// Detailed guide page: intro, tips, reminder, and role-specific buttons.
class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.article});

  final GuideArticle article;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final a = article;
    final bookmarked = app.isBookmarked(a.id);

    String reminderLabel;
    switch (a.kind) {
      case ArticleKind.support:
        reminderLabel = 'Try this today';
      case ArticleKind.newborn:
      case ArticleKind.babyCare:
        reminderLabel = 'Safety reminder';
      default:
        reminderLabel = 'Important reminder';
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Row(
              children: [
                const BackCircleButton(),
                const Spacer(),
                if (a.canBookmark)
                  OutlinedButton.icon(
                    onPressed: () => app.toggleBookmark(a.id),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44), shape: const StadiumBorder()),
                    icon: Icon(bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
                    label: Text(bookmarked ? 'Saved' : 'Bookmark'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (a.kind != ArticleKind.info) ...[
              IllustrationPlaceholder(label: 'Illustration: ${a.title}'),
              const SizedBox(height: 16),
            ],
            Text(a.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(a.intro, style: const TextStyle(fontSize: 15, height: 1.6)),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CardLabel(a.tipsLabel),
                  const SizedBox(height: 10),
                  NumberedSteps(a.tips),
                ],
              ),
            ),
            if (a.reminder.isNotEmpty) ...[
              const SizedBox(height: 14),
              AppCard(
                color: AppColors.yellowBg,
                bordered: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CardLabel(reminderLabel, color: AppColors.yellowText),
                    const SizedBox(height: 6),
                    Text(a.reminder, style: const TextStyle(fontSize: 14, height: 1.5)),
                  ],
                ),
              ),
            ],

            // Father support guides: Mark as Read / Add to My Tasks / Favorite
            if (a.kind == ArticleKind.support) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  _ActionButton(
                    label: app.isRead(a.id) ? 'Read ✓' : 'Mark as Read',
                    on: app.isRead(a.id),
                    onTap: () => app.toggleRead(a.id),
                  ),
                  const SizedBox(width: 8),
                  _ActionButton(
                    label: app.isAddedToTasks(a.id) ? 'Added ✓' : 'Add to My Tasks',
                    on: app.isAddedToTasks(a.id),
                    onTap: () {
                      app.addToTasks(a.id, a.task);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Added to Today\'s Dad Checklist.')),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  _ActionButton(
                    label: app.isFavorite(a.id) ? 'Favorite ♥' : 'Favorite',
                    on: app.isFavorite(a.id),
                    onTap: () => app.toggleFavorite(a.id),
                  ),
                ],
              ),
            ],

            // Father newborn guides: I Learned This
            if (a.kind == ArticleKind.newborn) ...[
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () => app.toggleLearned(a.id),
                style: app.isLearned(a.id)
                    ? ElevatedButton.styleFrom(backgroundColor: AppColors.greenBg, foregroundColor: AppColors.green)
                    : null,
                child: Text(app.isLearned(a.id) ? 'Learned ✓' : 'I Learned This'),
              ),
            ],
            const SizedBox(height: 16),
            const DisclaimerText(
              text: 'Educational information only. Always follow your healthcare provider\'s advice.',
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          backgroundColor: on ? AppColors.primary : Colors.white,
          foregroundColor: on ? Colors.white : AppColors.primaryDark,
          side: BorderSide(color: on ? AppColors.primary : AppColors.inputBorder, width: 1.5),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}