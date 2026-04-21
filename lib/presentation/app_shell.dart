import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/oddcreator_theme.dart';
import '../features/analytics/presentation/dashboard_screen.dart';
import '../features/analytics/presentation/analytics_screen.dart';
import '../features/recommendations/presentation/recommendation_feed_screen.dart';
import '../features/brand/presentation/brand_profile_screen.dart';
import '../features/platforms/presentation/platform_connect_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _currentIndex = 0;

  static const _screens = [
    DashboardScreen(),
    AnalyticsScreen(),
    RecommendationFeedScreen(),
    BrandProfileScreen(),
    PlatformConnectScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: OddCreatorColors.navBar,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: NavigationBar(
            backgroundColor: OddCreatorColors.navBar,
            surfaceTintColor: Colors.transparent,
            indicatorColor: OddCreatorColors.mintGreen.withValues(alpha: 0.2),
            selectedIndex: _currentIndex,
            height: 72,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            onDestinationSelected: (index) {
              setState(() => _currentIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined, color: OddCreatorColors.navInactive),
                selectedIcon: Icon(Icons.dashboard_rounded, color: OddCreatorColors.mintGreen),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined, color: OddCreatorColors.navInactive),
                selectedIcon: Icon(Icons.insights_rounded, color: OddCreatorColors.mintGreen),
                label: 'Analytics',
              ),
              NavigationDestination(
                icon: Icon(Icons.auto_awesome_outlined, color: OddCreatorColors.navInactive),
                selectedIcon: Icon(Icons.auto_awesome, color: OddCreatorColors.mintGreen),
                label: 'AI',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline, color: OddCreatorColors.navInactive),
                selectedIcon: Icon(Icons.person_rounded, color: OddCreatorColors.mintGreen),
                label: 'Brand',
              ),
              NavigationDestination(
                icon: Icon(Icons.link_outlined, color: OddCreatorColors.navInactive),
                selectedIcon: Icon(Icons.link_rounded, color: OddCreatorColors.mintGreen),
                label: 'Platforms',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
