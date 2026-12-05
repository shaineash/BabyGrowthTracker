import 'package:flutter/material.dart';

import '../../data/models/user_profile.dart';
import 'setup_form.dart';

class MotherSetupScreen extends StatelessWidget {
  const MotherSetupScreen({super.key});

  @override
  Widget build(BuildContext context) => const SetupForm(role: ParentRole.mother);
}
