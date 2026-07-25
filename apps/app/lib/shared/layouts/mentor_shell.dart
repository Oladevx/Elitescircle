import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_mentor_app/core/router/route_names.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/layouts/responsive_layout.dart';
import 'package:kingdom_mentor_app/state/auth/auth_providers.dart';

/// Navigation shell for Mentor users.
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
    (RouteNames.mentorDashboard, 'Dashboard', Icons.dashboard_outlined),
    (RouteNames.mentorPrograms, 'Programs', Icons.auto_stories_outlined),
    (RouteNames.mentorCohorts, 'Cohorts', Icons.date_range_outlined),
    (RouteNames.mentorStudents, 'Students Roster', Icons.groups_outlined),
    (RouteNames.mentorLearning, 'Curriculum', Icons.menu_book_outlined),
    (RouteNames.mentorCommunity, 'Community', Icons.forum_outlined),
    (RouteNames.mentorBooking, 'Availability', Icons.event_available_outlined),
    (RouteNames.mentorLiveSessions, 'Live Sessions', Icons.video_camera_front_outlined),
    (RouteNames.mentorPrayerRoom, 'Prayer Requests', Icons.volunteer_activism_outlined),
    (RouteNames.mentorStore, 'Store Items', Icons.storefront_outlined),
    (RouteNames.mentorEvents, 'Events', Icons.event_outlined),
    (RouteNames.mentorPayouts, 'Payouts', Icons.payments_outlined),
    (RouteNames.mentorAnalytics, 'Analytics', Icons.insights_outlined),
    (RouteNames.mentorProfile, 'Profile', Icons.person_outline),
  ];

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = _mobileDestinations.indexWhere((d) => location.startsWith(d.$1));
    return index < 0 ? 0 : index;
  }

  int _calculateDesktopIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = _allDestinations.indexWhere((d) => location.startsWith(d.$1));
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);

    return ResponsiveLayout(
      mobile: Scaffold(
        body: child,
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
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: NavigationRail(
                        selectedIndex: _calculateDesktopIndex(context),
                        onDestinationSelected: (index) {
                          context.go(_allDestinations[index].$1);
                        },
                        extended: true,
                        minExtendedWidth: 200,
                        leading: Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                          child: Row(
                            children: [
                              Icon(Icons.workspace_premium_rounded, color: theme.colorScheme.secondary, size: 28),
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
                        trailing: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Divider(),
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor: theme.colorScheme.secondaryContainer,
                                    child: Text(
                                      user?.email?.substring(0, 1).toUpperCase() ?? 'M',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      user?.email ?? 'Mentor',
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.logout_rounded, size: 16),
                                    onPressed: () => ref.read(authStateNotifierProvider.notifier).signOut(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        destinations: _allDestinations
                            .map(
                              (d) => NavigationRailDestination(
                                icon: Icon(d.$3),
                                label: Text(d.$2),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                );
              },
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
