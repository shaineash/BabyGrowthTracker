import 'package:flutter/material.dart';

import '../../data/models/user_profile.dart';
import 'setup_form.dart';

class FatherSetupScreen extends StatelessWidget {
  const FatherSetupScreen({super.key});

  @override
  Widget build(BuildContext context) => const SetupForm(role: ParentRole.father);
}
