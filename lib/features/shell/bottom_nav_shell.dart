import 'dart:ui';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../screens/explore/explore_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../home/screens/home_screen.dart';
import '../home/screens/progress_screen.dart';
import '../home/screens/daily_dose_screen.dart';
import 'tab_switch_notifier.dart';

class BottomNavShell extends StatefulWidget {
  const BottomNavShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<BottomNavShell> createState() => _BottomNavShellState();
}

class _BottomNavShellState extends State<BottomNavShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    tabSwitch.addListener(_onTabSwitch);
  }

  @override
  void dispose() {
    tabSwitch.removeListener(_onTabSwitch);
    super.dispose();
  }

  void _onTabSwitch() {
    if (tabSwitch.index != _currentIndex && mounted) {
      setState(() => _currentIndex = tabSwitch.index);
    }
  }

  late final List<Widget> _screens = [
    const HomeScreen(),
    const ExploreScreen(),
    const DailyDoseScreen(),
    const ProgressScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color navActive = theme.colorScheme.primary;
    final Color navInactive =
        theme.textTheme.bodySmall?.color ?? theme.colorScheme.secondary;

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      extendBody: true,
      bottomNavigationBar: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: (theme.bottomNavigationBarTheme.backgroundColor ??
                      theme.scaffoldBackgroundColor)
                  .withValues(alpha: 0.92),
              border: Border(
                top: BorderSide(
                  color: navActive.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: navActive,
              unselectedItemColor: navInactive.withValues(alpha: 0.6),
              showUnselectedLabels: true,
              selectedLabelStyle: AppTextStyles.caption
                  .copyWith(color: navActive, fontWeight: FontWeight.bold),
              unselectedLabelStyle: AppTextStyles.caption.copyWith(
                color: navInactive.withValues(alpha: 0.85),
              ),
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.dashboard_outlined),
                  activeIcon: Icon(
                    Icons.dashboard,
                    shadows: [Shadow(color: navActive, blurRadius: 10)],
                  ),
                  label: 'Nexus',
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.travel_explore_outlined),
                  activeIcon: Icon(
                    Icons.travel_explore,
                    shadows: [Shadow(color: navActive, blurRadius: 10)],
                  ),
                  label: 'Explore',
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.flash_on_outlined),
                  activeIcon: Icon(
                    Icons.flash_on,
                    shadows: [Shadow(color: navActive, blurRadius: 10)],
                  ),
                  label: 'DDoS',
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.auto_graph_outlined),
                  activeIcon: Icon(
                    Icons.auto_graph,
                    shadows: [Shadow(color: navActive, blurRadius: 10)],
                  ),
                  label: 'Stats',
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.person_outline),
                  activeIcon: Icon(
                    Icons.person,
                    shadows: [Shadow(color: navActive, blurRadius: 10)],
                  ),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

