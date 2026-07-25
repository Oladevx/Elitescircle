import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_mentor_app/core/router/route_names.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/layouts/responsive_layout.dart';
import 'package:kingdom_mentor_app/shared/navigation/app_navigation_sidebar.dart';
import 'package:kingdom_mentor_app/state/auth/auth_providers.dart';

/// Redesigned 2026 Navigation Shell for Mentor Users
class MentorShell extends ConsumerWidget {
  const MentorShell({
    required this.child,
    super.key,
  });

  final Widget child;

  static const List<NavDestinationItem> _destinations = [
    NavDestinationItem(
      route: RouteNames.mentorDashboard,
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
      sectionHeader: 'Main Operations',
    ),
    NavDestinationItem(
      route: RouteNames.mentorPrograms,
      label: 'Programs Catalog',
      icon: Icons.auto_stories_outlined,
      selectedIcon: Icons.auto_stories_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.mentorCohorts,
      label: 'Active Cohorts',
      icon: Icons.date_range_outlined,
      selectedIcon: Icons.date_range_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.mentorStudents,
      label: 'Student Roster',
      icon: Icons.groups_outlined,
      selectedIcon: Icons.groups_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.mentorLearning,
      label: 'Curriculum Builder',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.mentorLiveSessions,
      label: 'Live Jitsi Rooms',
      icon: Icons.video_camera_front_outlined,
      selectedIcon: Icons.video_camera_front_rounded,
      sectionHeader: 'Live Engagement',
    ),
    NavDestinationItem(
      route: RouteNames.mentorBooking,
      label: 'Availability & 1-on-1s',
      icon: Icons.event_available_outlined,
      selectedIcon: Icons.event_available_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.mentorPrayerRoom,
      label: 'Prayer Requests',
      icon: Icons.volunteer_activism_outlined,
      selectedIcon: Icons.volunteer_activism_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.mentorCommunity,
      label: 'Community Forum',
      icon: Icons.forum_outlined,
      selectedIcon: Icons.forum_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.mentorPayouts,
      label: 'Payouts & Earnings',
      icon: Icons.payments_outlined,
      selectedIcon: Icons.payments_rounded,
      sectionHeader: 'Analytics & Settings',
    ),
    NavDestinationItem(
      route: RouteNames.mentorAnalytics,
      label: 'Performance Analytics',
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.mentorProfile,
      label: 'Mentor Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  int _calculateBottomNavIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith(RouteNames.mentorPrograms)) return 1;
    if (location.startsWith(RouteNames.mentorStudents)) return 2;
    if (location.startsWith(RouteNames.mentorPayouts)) return 3;
    if (location.startsWith(RouteNames.mentorProfile)) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final selectedBottomIndex = _calculateBottomNavIndex(context);

    return ResponsiveLayout(
      mobile: Scaffold(
        appBar: AppBar(
          title: const Text('Mentor Portal', style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_rounded),
              onPressed: () => ref.read(authStateNotifierProvider.notifier).signOut(),
            ),
          ],
        ),
        drawer: Drawer(
          child: AppNavigationSidebar(
            destinations: _destinations,
            portalTitle: 'KingdomMentor',
            portalBadge: 'MENTOR CONSOLE',
            userEmail: user?.email ?? 'Mentor',
            onSignOut: () => ref.read(authStateNotifierProvider.notifier).signOut(),
          ),
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: child,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedBottomIndex,
          onDestinationSelected: (index) {
            switch (index) {
              case 0:
                context.go(RouteNames.mentorDashboard);
              case 1:
                context.go(RouteNames.mentorPrograms);
              case 2:
                context.go(RouteNames.mentorStudents);
              case 3:
                context.go(RouteNames.mentorPayouts);
              case 4:
                context.go(RouteNames.mentorProfile);
            }
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
            NavigationDestination(icon: Icon(Icons.auto_stories_outlined), selectedIcon: Icon(Icons.auto_stories_rounded), label: 'Programs'),
            NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups_rounded), label: 'Roster'),
            NavigationDestination(icon: Icon(Icons.payments_outlined), selectedIcon: Icon(Icons.payments_rounded), label: 'Payouts'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
      desktop: Scaffold(
        body: Row(
          children: [
            AppNavigationSidebar(
              destinations: _destinations,
              portalTitle: 'KingdomMentor',
              portalBadge: 'MENTOR CONSOLE',
              userEmail: user?.email ?? 'Mentor',
              onSignOut: () => ref.read(authStateNotifierProvider.notifier).signOut(),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
