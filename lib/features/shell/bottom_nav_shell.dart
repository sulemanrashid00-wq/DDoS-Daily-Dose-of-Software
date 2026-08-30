import 'dart:ui';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../screens/explore/explore_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../home/screens/home_screen.dart';
import '../home/screens/progress_screen.dart';
import '../home/screens/daily_dose_screen.dart';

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
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      extendBody: true,
      bottomNavigationBar: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.canvas.withValues(alpha: 0.8),
              border: Border(
                top: BorderSide(
                  color: AppColors.neonAmber.withValues(alpha: 0.3),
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
              selectedItemColor: AppColors.neonAmber,
              unselectedItemColor: AppColors.textSecondary.withValues(alpha: 0.5),
              showUnselectedLabels: true,
              selectedLabelStyle: AppTextStyles.caption.copyWith(color: AppColors.neonAmber, fontWeight: FontWeight.bold),
              unselectedLabelStyle: AppTextStyles.caption,
              items: [
                BottomNavigationBarItem(
                  icon: Icon(Icons.dashboard_outlined),
                  activeIcon: Icon(Icons.dashboard, shadows: [Shadow(color: AppColors.neonAmber, blurRadius: 10)]),
                  label: 'Nexus',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.travel_explore_outlined),
                  activeIcon: Icon(Icons.travel_explore, shadows: [Shadow(color: AppColors.neonAmber, blurRadius: 10)]),
                  label: 'Explore',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.flash_on_outlined),
                  activeIcon: Icon(Icons.flash_on, shadows: [Shadow(color: AppColors.neonAmber, blurRadius: 10)]),
                  label: 'DDoS',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.auto_graph_outlined),
                  activeIcon: Icon(Icons.auto_graph, shadows: [Shadow(color: AppColors.neonAmber, blurRadius: 10)]),
                  label: 'Stats',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person, shadows: [Shadow(color: AppColors.neonAmber, blurRadius: 10)]),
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
