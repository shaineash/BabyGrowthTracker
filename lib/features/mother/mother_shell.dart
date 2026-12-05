import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/services/app_state.dart';
import '../shared/profile_tab.dart';
import 'mother_growth_tab.dart';
import 'mother_guide_tab.dart';
import 'mother_habits_tab.dart';
import 'mother_home_tab.dart';

/// Mother dashboard with bottom navigation:
/// Home · Growth · Guide · Habits · Profile.
/// The back button returns to the previously opened tab.
class MotherShell extends StatefulWidget {
  const MotherShell({super.key});

  @override
  State<MotherShell> createState() => _MotherShellState();
}

class _MotherShellState extends State<MotherShell> {
  static const home = 0, growth = 1, guide = 2, habits = 3;

  int _tab = home;
  final List<int> _history = [];
  int _growthMode = 0; // 0 Pregnancy, 1 My Child
  int _guideTab = 0; // 0 Mom Care, 1 Baby Care, 2 Recipe

  @override
  void initState() {
    super.initState();
    final user = context.read<AppState>().user;
    if (user != null && !user.isPregnant) _growthMode = 1;
  }

  void _goTo(int tab) {
    if (tab == _tab) return;
    setState(() {
      if (tab == home) {
        _history.clear();
      } else {
        _history.add(_tab);
      }
      _tab = tab;
    });
  }

  void _back() {
    setState(() => _tab = _history.isEmpty ? home : _history.removeLast());
  }

  /// Called from the Baby Profile screen to jump to a section.
  void _openSection(String section) {
    switch (section) {
      case 'growth':
        _growthMode = (context.read<AppState>().user?.isPregnant ?? true) ? 0 : 1;
        _goTo(growth);
      case 'milestones':
        _growthMode = 1;
        _goTo(growth);
      case 'nutrition':
        _guideTab = 2;
        _goTo(guide);
      case 'care':
        _guideTab = 1;
        _goTo(guide);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _tab == home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: _tab,
            children: [
              MotherHomeTab(
                onOpenGrowth: (mode) {
                  _growthMode = mode;
                  _goTo(growth);
                },
                onOpenHabits: () => _goTo(habits),
              ),
              MotherGrowthTab(
                mode: _growthMode,
                onModeChanged: (m) => setState(() => _growthMode = m),
                onBack: _back,
              ),
              MotherGuideTab(
                tab: _guideTab,
                onTabChanged: (t) => setState(() => _guideTab = t),
                onBack: _back,
              ),
              MotherHabitsTab(onBack: _back),
              ProfileTab(isFather: false, onBack: _back, onSection: _openSection),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: _goTo,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.trending_up_rounded), label: 'Growth'),
            NavigationDestination(
                icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book_rounded), label: 'Guide'),
            NavigationDestination(
                icon: Icon(Icons.check_circle_outline_rounded),
                selectedIcon: Icon(Icons.check_circle_rounded),
                label: 'Habits'),
            NavigationDestination(
                icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
