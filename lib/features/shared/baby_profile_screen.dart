import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helpers.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/sample/pregnancy_data.dart';
import '../../data/services/app_state.dart';
import 'notifications_screen.dart';

/// Shared baby profile (same data for Mom and Dad).
/// [onSection] lets the dashboard jump to a tab: 'growth', 'milestones', 'nutrition', 'care'.
class BabyProfileScreen extends StatefulWidget {
  const BabyProfileScreen({super.key, required this.isFather, required this.onSection});

  final bool isFather;
  final ValueChanged<String> onSection;

  @override
  State<BabyProfileScreen> createState() => _BabyProfileScreenState();
}

class _BabyProfileScreenState extends State<BabyProfileScreen> {
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: context.read<AppState>().babyName);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _go(String section) {
    Navigator.of(context).pop();
    widget.onSection(section);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final user = app.user;
    final DateTime? birth = (user != null && !user.isPregnant) ? user.babyBirthDate : null;
    final born = birth != null;
    final initial = _name.text.trim().isEmpty ? 'B' : _name.text.trim()[0].toUpperCase();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            const PageHeader(title: 'Baby Profile'),
            const SizedBox(height: 20),
            Center(
              child: CircleAvatar(
                radius: 44,
                backgroundColor: AppColors.yellowBg,
                child: Text(initial,
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.yellowText)),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                'Saved to your account',
                style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
            ),
            const SizedBox(height: 16),
            LabeledField(label: 'Baby\'s Name', controller: _name),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  FocusScope.of(context).unfocus();
                  await app.setBabyName(_name.text.trim());
                  messenger.showSnackBar(const SnackBar(content: Text('Baby profile saved.')));
                },
                child: const Text('Save'),
              ),
            ),
            AppCard(
              child: Row(
                children: [
                  Expanded(
                    child: _info(
                      born ? 'Birth date' : 'Due date',
                      DateHelpers.format(birth ?? app.dueDate),
                    ),
                  ),
                  Expanded(
                    child: _info(
                      born ? 'Age' : 'Stage',
                      birth != null
                          ? '${DateHelpers.ageLabel(birth)} · ${devStages[DateHelpers.stageIndex(birth)].shortName}'
                          : 'Week ${app.pregnancyWeek} · ${DateHelpers.trimesterLabel(app.pregnancyWeek)}',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _row('Growth and Development', () => _go('growth')),
                  _row('Milestones', () => _go('milestones')),
                  _row('Health and Appointments', () => openNotifications(context, isFather: widget.isFather)),
                  _row('Nutrition', () => _go('nutrition')),
                  _row('Care Guide', () => _go('care'), last: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w700)),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        ],
      );

  Widget _row(String title, VoidCallback onTap, {bool last = false}) => Column(
        children: [
          ListTile(
            onTap: onTap,
            title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
          if (!last) const Divider(height: 1, color: Color(0xFFF0EBF5)),
        ],
      );
}