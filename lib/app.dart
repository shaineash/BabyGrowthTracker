import 'package:flutter/material.dart';

import 'core/routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/sign_up_screen.dart';
import 'features/father/father_shell.dart';
import 'features/mother/mother_shell.dart';
import 'features/onboarding/splash_screen.dart';
import 'features/onboarding/welcome_screen.dart';
import 'features/setup/father_setup_screen.dart';
import 'features/setup/mother_setup_screen.dart';
import 'features/setup/role_select_screen.dart';

class BabyGrowthApp extends StatelessWidget {
  const BabyGrowthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Baby Growth Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: Routes.splash,
      routes: {
        Routes.splash: (_) => const SplashScreen(),
        Routes.welcome: (_) => const WelcomeScreen(),
        Routes.signUp: (_) => const SignUpScreen(),
        Routes.login: (_) => const LoginScreen(),
        Routes.role: (_) => const RoleSelectScreen(),
        Routes.motherSetup: (_) => const MotherSetupScreen(),
        Routes.fatherSetup: (_) => const FatherSetupScreen(),
        Routes.motherHome: (_) => const MotherShell(),
        Routes.fatherHome: (_) => const FatherShell(),
      },
    );
  }
}