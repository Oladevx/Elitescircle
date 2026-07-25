import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_mentor_app/core/router/route_names.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/layouts/responsive_layout.dart';
import 'package:kingdom_mentor_app/state/auth/auth_providers.dart';

/// Navigation shell for Mentor users with Drawer access to all routes on mobile.
class MentorShell extends ConsumerWidget {
  const MentorShell({
    required this.child,
    super.key,
  });

  final Widget child;

  static const _mobileDestinations = [
    (RouteNames.mentorDashboard, 'Dashboard', Icons.dashboard_outlined, Icons.dashboard_rounded),
    (RouteNames.mentorPrograms, 'Programs', Icons.auto_stories_outlined, Icons.auto_stories_rounded),
    (RouteNames.mentorStudents, 'Roster', Icons.groups_outlined, Icons.groups_rounded),
    (RouteNames.mentorPayouts, 'Payouts', Icons.payments_outlined, Icons.payments_rounded),
    (RouteNames.mentorProfile, 'Profile', Icons.person_outline, Icons.person_rounded),
  ];

  static const _allDestinations = [
    (RouteNames.mentorDashboard, 'Dashboard', Icons.dashboard_outlined, Icons.dashboard_rounded),
    (RouteNames.mentorPrograms, 'Programs', Icons.auto_stories_outlined, Icons.auto_stories_rounded),
    (RouteNames.mentorCohorts, 'Cohorts', Icons.date_range_outlined, Icons.date_range_rounded),
    (RouteNames.mentorStudents, 'Students Roster', Icons.groups_outlined, Icons.groups_rounded),
    (RouteNames.mentorLearning, 'Curriculum', Icons.menu_book_outlined, Icons.menu_book_rounded),
    (RouteNames.mentorCommunity, 'Community', Icons.forum_outlined, Icons.forum_rounded),
    (RouteNames.mentorBooking, 'Availability', Icons.event_available_outlined, Icons.event_available_rounded),
    (RouteNames.mentorLiveSessions, 'Live Sessions', Icons.video_camera_front_outlined, Icons.video_camera_front_rounded),
    (RouteNames.mentorPrayerRoom, 'Prayer Requests', Icons.volunteer_activism_outlined, Icons.volunteer_activism_rounded),
    (RouteNames.mentorStore, 'Store Items', Icons.storefront_outlined, Icons.storefront_rounded),
    (RouteNames.mentorEvents, 'Events', Icons.event_outlined, Icons.event_rounded),
    (RouteNames.mentorPayouts, 'Payouts', Icons.payments_outlined, Icons.payments_rounded),
    (RouteNames.mentorAnalytics, 'Analytics', Icons.insights_outlined, Icons.insights_rounded),
    (RouteNames.mentorProfile, 'Profile', Icons.person_outline, Icons.person_rounded),
  ];

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = _mobileDestinations.indexWhere((d) => location.startsWith(d.$1));
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final location = GoRouterState.of(context).matchedLocation;

    return ResponsiveLayout(
      mobile: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Icon(Icons.workspace_premium_rounded, color: theme.colorScheme.secondary, size: 24),
              const SizedBox(width: 8),
              const Text('Mentor Portal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_rounded),
              tooltip: 'Sign Out',
              onPressed: () => ref.read(authStateNotifierProvider.notifier).signOut(),
            ),
          ],
        ),
        drawer: Drawer(
          child: Column(
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: theme.colorScheme.secondaryContainer),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: theme.colorScheme.secondary,
                      child: Text(
                        user?.email?.substring(0, 1).toUpperCase() ?? 'M',
                        style: TextStyle(color: theme.colorScheme.onSecondary, fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Mentor Portal', style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.onSecondaryContainer)),
                          Text(user?.email ?? 'Mentor', style: TextStyle(fontSize: 12, color: theme.colorScheme.onSecondaryContainer.withValues(alpha: 0.8)), overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _allDestinations.length,
                  itemBuilder: (context, index) {
                    final item = _allDestinations[index];
                    final isSelected = location.startsWith(item.$1);

                    return ListTile(
                      leading: Icon(isSelected ? item.$4 : item.$3, color: isSelected ? theme.colorScheme.secondary : null),
                      title: Text(item.$2, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                      selected: isSelected,
                      onTap: () {
                        Navigator.of(context).pop(); // Close drawer
                        context.go(item.$1);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(child: child),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _calculateSelectedIndex(context),
          onDestinationSelected: (index) {
            context.go(_mobileDestinations[index].$1);
          },
          destinations: _mobileDestinations
              .map(
                (d) => NavigationDestination(
                  icon: Icon(d.$3),
                  selectedIcon: Icon(d.$4),
                  label: d.$2,
                ),
              )
              .toList(),
        ),
      ),
      desktop: Scaffold(
        body: Row(
          children: [
            Container(
              width: 240,
              color: theme.colorScheme.surfaceContainerLow,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        ClipRRect(
  borderRadius: BorderRadius.circular(6),
  child: Image.asset(
    'assets/images/logo.png',
    width: 28,
    height: 28,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) => Icon(Icons.workspace_premium_rounded, color: theme.colorScheme.secondary, size: 28),
  ),
),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Mentor Portal',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                      itemCount: _allDestinations.length,
                      itemBuilder: (context, index) {
                        final item = _allDestinations[index];
                        final isSelected = location.startsWith(item.$1);

                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isSelected ? theme.colorScheme.secondaryContainer : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: ListTile(
                            dense: true,
                            leading: Icon(
                              isSelected ? item.$4 : item.$3,
                              color: isSelected ? theme.colorScheme.onSecondaryContainer : theme.colorScheme.onSurfaceVariant,
                              size: 20,
                            ),
                            title: Text(
                              item.$2,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? theme.colorScheme.onSecondaryContainer : theme.colorScheme.onSurface,
                              ),
                            ),
                            onTap: () => context.go(item.$1),
                          ),
                        );
                      },
                    ),
                  ),

                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: theme.colorScheme.secondaryContainer,
                          child: Text(
                            user?.email?.substring(0, 1).toUpperCase() ?? 'M',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            user?.email ?? 'Mentor',
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.logout_rounded, size: 18),
                          tooltip: 'Sign Out',
                          onPressed: () => ref.read(authStateNotifierProvider.notifier).signOut(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: SafeArea(child: child)),
          ],
        ),
      ),
    );
  }
}
