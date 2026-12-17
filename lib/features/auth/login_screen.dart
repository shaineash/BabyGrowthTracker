import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/user_profile.dart';
import '../../data/services/app_state.dart';
import '../../data/services/auth_errors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email;
  final _password = TextEditingController();
  bool _showPassword = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final app = context.read<AppState>();
    setState(() => _busy = true);
    try {
      await app.logIn(email: _email.text, password: _password.text);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyAuthError(e))));
      return;
    }
    if (!mounted) return;

    final user = app.user;
    final next = Routes.startFor(
      hasRole: user?.role != null,
      isMother: user?.role == ParentRole.mother,
      setupComplete: user?.setupComplete ?? false,
    );
    Navigator.of(context).pushNamedAndRemoveUntil(next, (r) => false);
  }

  Future<void> _forgotPassword() async {
    final messenger = ScaffoldMessenger.of(context);
    if (Validators.email(_email.text) != null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Enter your email above, then tap Forgot Password again.')),
      );
      return;
    }
    try {
      await context.read<AppState>().sendPasswordReset(_email.text);
      messenger.showSnackBar(SnackBar(
        content: Text('A password reset link was sent to ${_email.text.trim()}. Check your inbox and spam folder.'),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyAuthError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: [
              const Align(alignment: Alignment.centerLeft, child: BackCircleButton()),
              const SizedBox(height: 16),
              Container(
                height: 140,
                decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(24)),
                child: const Icon(Icons.child_care_rounded, size: 90, color: AppColors.primary),
              ),
              const SizedBox(height: 20),
              const Text('Welcome Back!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              const Text('Log in to continue your journey.', style: TextStyle(fontSize: 15, color: AppColors.textMuted)),
              const SizedBox(height: 20),
              LabeledField(
                label: 'Email Address',
                controller: _email,
                hint: 'you@example.com',
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: 14),
              LabeledField(
                label: 'Password',
                controller: _password,
                hint: 'Your password',
                obscure: !_showPassword,
                validator: (v) => Validators.required(v, 'Please enter your password.'),
                suffix: IconButton(
                  icon: Icon(_showPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                  onPressed: () => setState(() => _showPassword = !_showPassword),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: _forgotPassword, child: const Text('Forgot Password?')),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : const Text('Log In'),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('New here?', style: TextStyle(color: AppColors.textMuted)),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushReplacementNamed(Routes.signUp),
                    child: const Text('Create an Account'),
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