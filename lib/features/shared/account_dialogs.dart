import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../data/services/app_state.dart';
import '../../data/services/auth_errors.dart';
import '../../data/services/community_store.dart';

/// Change password inside the app (current password → new password).
Future<void> showChangePasswordDialog(BuildContext context) async {
  final changed = await showDialog<bool>(context: context, builder: (_) => const _ChangePasswordDialog());
  if (changed == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password changed ✓')));
  }
}

/// Permanently deletes the account after confirming the password.
Future<void> showDeleteAccountDialog(BuildContext context) async {
  final nav = Navigator.of(context);
  final deleted = await showDialog<bool>(context: context, builder: (_) => const _DeleteAccountDialog());
  if (deleted == true) {
    nav.pushNamedAndRemoveUntil(Routes.welcome, (r) => false);
  }
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({required this.controller, required this.label, this.validator});

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String>? validator;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.label,
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Show password' : 'Hide password',
          onPressed: () => setState(() => _hidden = !_hidden),
          icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
        ),
      ),
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<AppState>().changePassword(currentPassword: _current.text, newPassword: _new.text);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      final msg = friendlyAuthError(e);
      setState(() {
        _busy = false;
        _error = msg == 'Incorrect email or password.' ? 'Your current password is incorrect.' : msg;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Password'),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PasswordField(
                controller: _current,
                label: 'Current password',
                validator: (v) => (v == null || v.isEmpty) ? 'Enter your current password.' : null,
              ),
              const SizedBox(height: 10),
              _PasswordField(
                controller: _new,
                label: 'New password',
                validator: (v) {
                  final base = Validators.password(v);
                  if (base != null) return base;
                  if (v == _current.text) return 'Choose a password different from the current one.';
                  return null;
                },
              ),
              const SizedBox(height: 10),
              _PasswordField(
                controller: _confirm,
                label: 'Confirm new password',
                validator: (v) => Validators.confirmPassword(v, _new.text),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w700)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context, false), child: const Text('Cancel')),
        TextButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Save'),
        ),
      ],
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final community = context.read<CommunityStore>();
    try {
      await context.read<AppState>().deleteAccount(
            password: _password.text,
            removeContent: community.removeUserContent,
            clearNotifications: community.clearNotifications,
          );
      await community.stop();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      final msg = friendlyAuthError(e);
      setState(() {
        _busy = false;
        _error = msg == 'Incorrect email or password.' ? 'Incorrect password.' : msg;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete Profile?'),
      content: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This permanently deletes your account, profile, saved progress, your Parent Community posts and '
                'comments, and your Mom–Dad link. This cannot be undone.',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 12),
              _PasswordField(
                controller: _password,
                label: 'Enter your password to confirm',
                validator: (v) => (v == null || v.isEmpty) ? 'Enter your password.' : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w700)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context, false), child: const Text('Cancel')),
        TextButton(
          onPressed: _busy ? null : _submit,
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: _busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Delete Forever'),
        ),
      ],
    );
  }
}