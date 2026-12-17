import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_helpers.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/profile_widgets.dart';
import '../../data/models/family_link.dart';
import '../../data/models/user_profile.dart';
import '../../data/services/app_state.dart';
import '../../data/services/auth_errors.dart';
import '../shared/logout.dart';

/// Shared setup form used by both Mother Setup and Father Setup.
/// The name from Sign Up is filled in automatically.
class SetupForm extends StatefulWidget {
  const SetupForm({super.key, required this.role});

  final ParentRole role;

  @override
  State<SetupForm> createState() => _SetupFormState();
}

class _SetupFormState extends State<SetupForm> {
  late final TextEditingController _name;
  late final TextEditingController _partner;
  late final TextEditingController _babyName;
  final _week = TextEditingController();
  final _motherEmail = TextEditingController();
  bool _pregnant = true;

  // Father ↔ Mother linking
  bool _link = false;
  bool _finding = false;
  String? _linkError;
  FamilyLink? _found;
  DateTime? _lmp;
  DateTime? _dueDate;
  DateTime? _birthDate;
  bool _busy = false;
  String _photo = '';

  /// True after Save was tapped, so missing required fields show in red.
  bool _tried = false;

  // Remembers which of week / due date the user changed, so they stay in sync.
  bool _weekEdited = false;
  bool _dueEdited = false;

  /// True when opened from Profile → Edit Profile (saving goes back to Profile).
  bool get _editing => ModalRoute.of(context)?.settings.arguments == 'edit';

  bool get _isMother => widget.role == ParentRole.mother;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppState>().user;
    _name = TextEditingController(text: user?.fullName ?? '');
    _partner = TextEditingController(text: user?.partnerName ?? '');
    _babyName = TextEditingController(text: user?.babyName ?? '');
    _photo = user?.photo ?? '';
    if (user != null && user.role != null) {
      // Editing an existing profile: start from what is saved.
      _pregnant = user.isPregnant;
      if (user.pregnancyWeek != null) _week.text = '${user.pregnancyWeek}';
      _dueDate = user.dueDate;
      _lmp = user.lmp;
      _birthDate = user.babyBirthDate;
    }
    // Already linked? Show the current link.
    if (user != null && user.linkedMotherEmail.isNotEmpty) {
      _link = true;
      _motherEmail.text = user.linkedMotherEmail;
      _found = FamilyLink(
        motherEmail: user.linkedMotherEmail,
        motherName: user.partnerName,
        isPregnant: user.isPregnant,
        pregnancyWeek: user.pregnancyWeek,
        dueDate: user.dueDate,
        babyName: user.babyName,
        babyBirthDate: user.babyBirthDate,
      );
    }
  }

  /// Last menstrual period is required for a pregnant Mother.
  bool get _needsLmp => _isMother && _pregnant;

  /// Pregnancy week is required for a pregnant Mother, and for a Father who
  /// is not linked to Mom's account (when linked, Mom's week is used).
  bool get _needsWeek => _pregnant && (_isMother || !_link);

  String? get _nameError => _name.text.trim().isEmpty ? 'Please enter your name.' : null;

  /// After birth (and not linked): baby's name and birth date are required.
  bool get _needsBaby => !_pregnant && (_isMother || !_link);

  String? get _babyNameError => _needsBaby && _babyName.text.trim().isEmpty ? 'Please enter your baby\'s name.' : null;

  String? get _birthError => _needsBaby && _birthDate == null ? 'Please select your baby\'s birth date.' : null;

  String? get _lmpError => _needsLmp && _lmp == null ? 'Please select the first day of your last period.' : null;

  String? get _weekError {
    if (!_needsWeek) return null;
    final w = int.tryParse(_week.text.trim());
    return w == null || w < 1 || w > 40 ? 'Please enter the pregnancy week (1–40).' : null;
  }

  @override
  void dispose() {
    for (final c in [_name, _partner, _babyName, _week, _motherEmail]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final app = context.read<AppState>();
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final editing = _editing;
    final found = _found;
    final linking = !_isMother && _link;
    if (linking && found == null) {
      setState(() => _linkError = 'Tap "Find & Link Mom\'s Account" first, or choose "Not now".');
      return;
    }
    if (_nameError != null || _lmpError != null || _weekError != null || _babyNameError != null || _birthError != null) {
      setState(() => _tried = true);
      messenger.showSnackBar(const SnackBar(content: Text('Please fill in the required fields marked with *.')));
      return;
    }
    setState(() => _busy = true);
    try {
      await app.setRole(widget.role);
      if (linking && found != null) {
        // Linked: Mom's details are used automatically.
        await app.saveSetup(
          displayName: _name.text,
          partnerName: found.motherName,
          isPregnant: found.isPregnant,
          dueDate: found.dueDate,
          babyName: found.babyName,
          babyBirthDate: found.babyBirthDate,
          photo: _photo,
        );
        await app.linkToMother(found);
      } else {
        if (!_isMother && !_link) await app.unlinkMother();
        await app.saveSetup(
          displayName: _name.text,
          partnerName: _partner.text,
          isPregnant: _pregnant,
          // If only one of week / due date was changed, the other is recalculated.
          pregnancyWeek: _dueEdited && !_weekEdited ? null : int.tryParse(_week.text),
          dueDate: _weekEdited && !_dueEdited ? null : _dueDate,
          photo: _photo,
          lmp: _lmp,
          babyName: _babyName.text,
          babyBirthDate: _birthDate,
        );
      }
    } catch (e) {
      if (mounted) setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text(friendlyAuthError(e))));
      return;
    }
    if (editing && nav.canPop()) {
      messenger.showSnackBar(const SnackBar(content: Text('Profile saved.')));
      nav.pop();
      return;
    }
    nav.pushNamedAndRemoveUntil(_isMother ? Routes.motherHome : Routes.fatherHome, (r) => false);
  }

  Future<void> _findMother() async {
    final app = context.read<AppState>();
    FocusScope.of(context).unfocus();
    setState(() {
      _finding = true;
      _linkError = null;
      _found = null;
    });
    try {
      final link = await app.findMother(email: _motherEmail.text, motherName: _partner.text);
      if (mounted) setState(() => _found = link);
    } on LinkException catch (e) {
      if (mounted) setState(() => _linkError = e.message);
    } catch (e) {
      if (mounted) setState(() => _linkError = friendlyAuthError(e));
    } finally {
      if (mounted) setState(() => _finding = false);
    }
  }

  Widget _pill(String label, bool value) =>
      _toggle(label, _pregnant == value, () => setState(() => _pregnant = value));

  Widget _toggle(String label, bool on, VoidCallback onTap) {
    return Expanded(
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: on ? AppColors.primary : Colors.white,
          foregroundColor: on ? Colors.white : AppColors.text,
          side: BorderSide(color: on ? AppColors.primary : AppColors.inputBorder, width: 1.5),
          minimumSize: const Size.fromHeight(50),
        ),
        child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
      ),
    );
  }

  /// Green card showing Mom's account details after a successful search.
  Widget _foundCard(FamilyLink f) {
    final details = f.isPregnant
        ? 'Pregnant · Week ${f.pregnancyWeek ?? '-'}'
            '${f.dueDate != null ? ' · Due ${DateHelpers.format(f.dueDate!)}' : ''}'
        : 'Baby already born${f.babyBirthDate != null ? ' · ${DateHelpers.format(f.babyBirthDate!)}' : ''}';
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.greenBg, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.green),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Found: ${f.motherName}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.green)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(details, style: const TextStyle(fontSize: 14, height: 1.5)),
          if (f.babyName.isNotEmpty) Text('Baby\'s name: ${f.babyName}', style: const TextStyle(fontSize: 14, height: 1.5)),
          const SizedBox(height: 4),
          const Text('These details are filled in automatically. Tap Save & Continue to finish linking.',
              style: TextStyle(fontSize: 12, height: 1.45, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // First-time setup can't be left with the back button: log out instead.
      canPop: _editing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) confirmLogOut(context, message: 'Your setup is not finished yet. You can log back in anytime to continue.');
      },
      child: Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: _editing ? const BackCircleButton() : const LogOutIconButton(),
            ),
            const SizedBox(height: 12),
            Text(
              _editing
                  ? 'Edit Profile'
                  : (_isMother ? 'Let\'s personalize your journey.' : 'Let\'s prepare you for fatherhood!'),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, height: 1.2),
            ),
            const SizedBox(height: 4),
            Text(
              _isMother ? 'You can change these anytime in your profile.' : 'We\'ll tailor tips to your family\'s stage.',
              style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
            ),
            const SizedBox(height: 8),
            const RequiredNote(),
            const SizedBox(height: 16),
            PhotoPickerField(photo: _photo, onChanged: (v) => setState(() => _photo = v)),
            const SizedBox(height: 20),
            LabeledField(
              label: _isMother ? 'Mother\'s Name' : 'Father\'s Name',
              required: true,
              errorText: _tried ? _nameError : null,
              onChanged: (_) {
                if (_tried) setState(() {});
              },
              controller: _name,
              hint: _isMother ? 'e.g. Ana Santos' : 'e.g. Marco Santos',
              textCapitalization: TextCapitalization.words,
            ),
            if (!_isMother) ...[
              const SizedBox(height: 14),
              LabeledField(
                label: 'Mother\'s Full Name',
                optional: !_link,
                controller: _partner,
                hint: 'e.g. Ana Santos Reyes',
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              const Text('Link to Mom\'s account?', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text(
                'Linking fills in the due date, baby\'s name and birth date from Mom\'s account and keeps them updated.',
                style: TextStyle(fontSize: 13, height: 1.45, color: AppColors.textMuted),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _toggle('Link it', _link, () => setState(() => _link = true)),
                  const SizedBox(width: 8),
                  _toggle('Not now', !_link, () => setState(() {
                        _link = false;
                        _linkError = null;
                      })),
                ],
              ),
              if (_link) ...[
                const SizedBox(height: 14),
                LabeledField(
                  label: 'Mother\'s Email',
                  controller: _motherEmail,
                  hint: 'mom@example.com',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _finding ? null : _findMother,
                  icon: _finding
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.link_rounded),
                  label: Text(_finding ? 'Searching…' : 'Find & Link Mom\'s Account'),
                ),
                if (_found != null) _foundCard(_found!),
              ],
              if (_linkError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_linkError!,
                      style: const TextStyle(color: AppColors.error, fontSize: 13, fontWeight: FontWeight.w700)),
                ),
            ],
            const SizedBox(height: 16),
            if (_isMother || !_link) ...[
            Text(_isMother ? 'Pregnancy Status' : 'Where is your family right now?',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Row(
              children: [
                _pill(_isMother ? 'Currently Pregnant' : 'Mom is Pregnant', true),
                const SizedBox(width: 8),
                _pill(_isMother ? 'Already Gave Birth' : 'We Have a Baby', false),
              ],
            ),
            const SizedBox(height: 16),
            if (_pregnant) ...[
              if (_isMother) ...[
                DateField(
                  label: 'Last Menstrual Period',
                  required: true,
                  value: _lmp,
                  firstDate: DateTime.now().subtract(const Duration(days: 300)),
                  lastDate: DateTime.now(),
                  errorText: _tried ? _lmpError : null,
                  onChanged: (d) => setState(() {
                    _lmp = d;
                    // Fill in the week from the period date if it wasn't typed.
                    if (!_weekEdited || _week.text.trim().isEmpty) {
                      _week.text = '${DateHelpers.weekFromLmp(d)}';
                      _weekEdited = true;
                    }
                  }),
                ),
                const SizedBox(height: 14),
              ],
              DateField(
                label: 'Expected Due Date',
                optional: true,
                value: _dueDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 300)),
                onChanged: (d) => setState(() {
                  _dueDate = d;
                  _dueEdited = true;
                }),
              ),
              const SizedBox(height: 14),
              NumberStepperField(
                label: 'Current Pregnancy Week',
                required: true,
                controller: _week,
                hint: 'Type or use the arrows (1–40)',
                errorText: _tried ? _weekError : null,
                onChanged: () => setState(() => _weekEdited = true),
              ),
              const SizedBox(height: 14),
              LabeledField(label: 'Baby\'s Name', optional: true, controller: _babyName, hint: 'If you\'ve chosen one'),
            ] else ...[
              LabeledField(
                label: 'Baby\'s Name',
                required: true,
                controller: _babyName,
                hint: 'e.g. Mia',
                textCapitalization: TextCapitalization.words,
                errorText: _tried ? _babyNameError : null,
                onChanged: (_) {
                  if (_tried) setState(() {});
                },
              ),
              const SizedBox(height: 14),
              DateField(
                label: 'Baby\'s Birth Date',
                required: true,
                errorText: _tried ? _birthError : null,
                value: _birthDate,
                lastDate: DateTime.now(),
                onChanged: (d) => setState(() => _birthDate = d),
              ),
            ],
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : Text(_editing ? 'Save Changes' : 'Save & Continue'),
            ),
          ],
        ),
      ),
    ),
    );
  }
}