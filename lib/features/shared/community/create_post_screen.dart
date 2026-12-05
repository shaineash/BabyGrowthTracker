import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/community_models.dart';
import '../../../data/services/app_state.dart';
import '../../../data/services/auth_errors.dart';
import '../../../data/services/community_store.dart';
import 'community_widgets.dart';

/// "Create Post" screen. Returns the new post's id when posted.
class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key, this.initialFlair = 'Tips'});

  final String initialFlair;

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  late String _flair = widget.initialFlair;
  bool _tried = false;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_title.text.trim().isEmpty) {
      setState(() => _tried = true);
      return;
    }
    final me = context.read<AppState>().user;
    if (me == null) return;
    setState(() => _busy = true);
    try {
      final id = await context.read<CommunityStore>().addPost(
            uid: me.uid,
            author: me.shortName,
            role: me.roleLabel,
            flair: _flair,
            title: _title.text,
            body: _body.text,
          );
      if (mounted) Navigator.of(context).pop(id);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyAuthError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<AppState>().user;
    final canPost = _title.text.trim().isNotEmpty && !_busy;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  const BackCircleButton(),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('Create Post', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                  ),
                  SizedBox(
                    width: 90,
                    child: ElevatedButton(
                      onPressed: _busy ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 42),
                        backgroundColor: canPost ? AppColors.primary : AppColors.border,
                        foregroundColor: canPost ? Colors.white : AppColors.textMuted,
                        shape: const StadiumBorder(),
                      ),
                      child: _busy
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Post'),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      NameAvatar(name: me?.shortName ?? ''),
                      const SizedBox(width: 10),
                      Text(me?.shortName ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                      RoleBadge(me?.roleLabel ?? 'Mom'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Choose a topic', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final f in communityFlairs)
                        ChoiceChipButton(label: f, selected: _flair == f, onTap: () => setState(() => _flair = f)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Title', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _title,
                    maxLength: 120,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'What\'s on your mind?',
                      errorText: _tried && _title.text.trim().isEmpty ? 'Please add a title.' : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text.rich(
                    TextSpan(
                      text: 'Details',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      children: [
                        TextSpan(
                          text: ' (optional)',
                          style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _body,
                    minLines: 6,
                    maxLines: 10,
                    maxLength: 2000,
                    decoration: const InputDecoration(
                      hintText: 'Share your story, idea, or question with other parents…',
                    ),
                  ),
                  const SizedBox(height: 14),
                  const AppCard(
                    color: AppColors.yellowBg,
                    bordered: false,
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'For urgent health concerns, contact your healthcare provider or go to the nearest hospital, not the community.',
                      style: TextStyle(fontSize: 13, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}