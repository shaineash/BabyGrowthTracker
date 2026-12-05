import 'package:flutter/material.dart';

import '../shared/profile_tab.dart';
import 'father_baby_tab.dart';
import 'father_home_tab.dart';
import 'father_support_tab.dart';
import 'father_tasks_tab.dart';

/// Father dashboard with bottom navigation:
/// Home · Support · Baby · Tasks · Profile.
class FatherShell extends StatefulWidget {
  const FatherShell({super.key});

  @override
  State<FatherShell> createState() => _FatherShellState();
}

class _FatherShellState extends State<FatherShell> {
  static const home = 0, support = 1, baby = 2, tasks = 3;

  int _tab = home;
  final List<int> _history = [];
  int _babyMode = 0; // 0 Newborn Care, 1 Growing, 2 Recipe
  int _taskMode = 0; // 0 Today, 1 Baby Preparation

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

  void _openSection(String section) {
    switch (section) {
      case 'growth':
      case 'milestones':
        _babyMode = 1;
        _goTo(baby);
      case 'nutrition':
        _babyMode = 2;
        _goTo(baby);
      case 'care':
        _babyMode = 0;
        _goTo(baby);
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
              FatherHomeTab(
                onOpenSupport: () => _goTo(support),
                onOpenBaby: (mode) {
                  _babyMode = mode;
                  _goTo(baby);
                },
                onOpenTasks: (mode) {
                  _taskMode = mode;
                  _goTo(tasks);
                },
              ),
              FatherSupportTab(onBack: _back),
              FatherBabyTab(
                mode: _babyMode,
                onModeChanged: (m) => setState(() => _babyMode = m),
                onBack: _back,
              ),
              FatherTasksTab(
                mode: _taskMode,
                onModeChanged: (m) => setState(() => _taskMode = m),
                onBack: _back,
              ),
              ProfileTab(isFather: true, onBack: _back, onSection: _openSection),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: _goTo,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.favorite_border_rounded), selectedIcon: Icon(Icons.favorite_rounded), label: 'Support'),
            NavigationDestination(
                icon: Icon(Icons.child_care_outlined), selectedIcon: Icon(Icons.child_care_rounded), label: 'Baby'),
            NavigationDestination(
                icon: Icon(Icons.task_alt_outlined), selectedIcon: Icon(Icons.task_alt_rounded), label: 'Tasks'),
            NavigationDestination(
                icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}