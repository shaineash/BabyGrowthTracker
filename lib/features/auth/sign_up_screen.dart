import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/services/app_state.dart';
import '../../data/sample/guide_data.dart';
import '../../data/services/auth_errors.dart';
import '../shared/guide_topic_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _middle = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _showPassword = false;
  bool _acceptTerms = false;
  bool _termsError = false;
  bool _busy = false;

  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = () => openGuideTopic(context, termsTopic);
  late final TapGestureRecognizer _privacyTap = TapGestureRecognizer()
    ..onTap = () => openGuideTopic(context, privacyTopic);

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    for (final c in [_first, _middle, _last, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final valid = _formKey.currentState!.validate();
    setState(() => _termsError = !_acceptTerms);
    if (!valid || !_acceptTerms) return;

    // Show the names with capital first letters (e.g. "juan" → "Juan").
    for (final c in [_first, _middle, _last]) {
      c.text = Validators.capitalizeName(c.text);
    }

    setState(() => _busy = true);
    try {
      await context.read<AppState>().signUp(
            firstName: _first.text,
            middleName: _middle.text,
            lastName: _last.text,
            email: _email.text,
            password: _password.text,
          );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.role, (r) => false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyAuthError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final eye = IconButton(
      tooltip: _showPassword ? 'Hide password' : 'Show password',
      icon: Icon(_showPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded),
      onPressed: () => setState(() => _showPassword = !_showPassword),
    );

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: [
              const Align(alignment: Alignment.centerLeft, child: BackCircleButton()),
              const SizedBox(height: 16),
              const Text('Create your account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              const Text('Start your parenting journey in a few steps.',
                  style: TextStyle(fontSize: 15, color: AppColors.textMuted)),
              const SizedBox(height: 8),
              const RequiredNote(),
              const SizedBox(height: 16),
              LabeledField(
                label: 'First Name',
                required: true,
                controller: _first,
                hint: 'Juan',
                autofillHints: const [AutofillHints.givenName],
                textCapitalization: TextCapitalization.words,
                validator: (v) => Validators.required(v, 'Please enter your first name.'),
              ),
              const SizedBox(height: 14),
              LabeledField(
                label: 'Middle Name',
                optional: true,
                controller: _middle,
                hint: 'Santos',
                autofillHints: const [AutofillHints.middleName],
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 14),
              LabeledField(
                label: 'Last Name',
                required: true,
                controller: _last,
                hint: 'Dela Cruz',
                autofillHints: const [AutofillHints.familyName],
                textCapitalization: TextCapitalization.words,
                validator: (v) => Validators.required(v, 'Please enter your last name.'),
              ),
              const SizedBox(height: 14),
              LabeledField(
                label: 'Email Address',
                required: true,
                controller: _email,
                hint: 'you@example.com',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
              ),
              const SizedBox(height: 14),
              LabeledField(
                label: 'Password',
                required: true,
                controller: _password,
                hint: 'At least 8 characters',
                obscure: !_showPassword,
                suffix: eye,
                validator: Validators.password,
              ),
              const SizedBox(height: 14),
              LabeledField(
                label: 'Confirm Password',
                required: true,
                controller: _confirm,
                hint: 'Re-enter password',
                obscure: !_showPassword,
                validator: (v) => Validators.confirmPassword(v, _password.text),
              ),
              const SizedBox(height: 10),
              CheckboxListTile(
                value: _acceptTerms,
                onChanged: (v) => setState(() {
                  _acceptTerms = v ?? false;
                  if (_acceptTerms) _termsError = false;
                }),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: Text.rich(
                  TextSpan(
                    style: const TextStyle(fontSize: 14, height: 1.4),
                    children: [
                      const TextSpan(text: 'I agree to the '),
                      TextSpan(
                        text: 'Terms of Use',
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, decoration: TextDecoration.underline),
                        recognizer: _termsTap,
                      ),
                      const TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, decoration: TextDecoration.underline),
                        recognizer: _privacyTap,
                      ),
                      const TextSpan(text: '.'),
                      const TextSpan(text: ' *', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              ),
              if (_termsError)
                const Text('Please accept the Terms and Privacy Policy.',
                    style: TextStyle(color: AppColors.error, fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : const Text('Create Account'),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account?', style: TextStyle(color: AppColors.textMuted)),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.login),
                    child: const Text('Log In'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}