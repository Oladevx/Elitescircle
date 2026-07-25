import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_mentor_app/core/router/route_names.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/layouts/responsive_layout.dart';
import 'package:kingdom_mentor_app/state/auth/auth_providers.dart';

/// Navigation shell for Student users.
class StudentShell extends ConsumerWidget {
  const StudentShell({
    required this.child,
    super.key,
  });

  final Widget child;

  static const _mobileDestinations = [
    (RouteNames.studentHome, 'Home', Icons.home_outlined, Icons.home_rounded),
    (RouteNames.studentMentors, 'Mentors', Icons.people_outline, Icons.people_rounded),
    (RouteNames.studentPrograms, 'Learning', Icons.school_outlined, Icons.school_rounded),
    (RouteNames.studentPrayerRoom, 'Prayer', Icons.volunteer_activism_outlined, Icons.volunteer_activism_rounded),
    (RouteNames.studentProfile, 'Profile', Icons.person_outline, Icons.person_rounded),
  ];

  static const _allDestinations = [
    (RouteNames.studentHome, 'Home', Icons.home_outlined),
    (RouteNames.studentMentors, 'Find Mentors', Icons.people_outline),
    (RouteNames.studentPrograms, 'My Programs', Icons.school_outlined),
    (RouteNames.studentPrayerRoom, 'Prayer Room', Icons.volunteer_activism_outlined),
    (RouteNames.studentBookings, 'My Consultations', Icons.calendar_month_outlined),
    (RouteNames.studentStore, 'Digital Store', Icons.storefront_outlined),
    (RouteNames.studentEvents, 'Events', Icons.event_outlined),
    (RouteNames.studentNotifications, 'Notifications', Icons.notifications_outlined),
    (RouteNames.studentProfile, 'My Profile', Icons.person_outline),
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
                              Icon(Icons.church_rounded, color: theme.colorScheme.primary, size: 28),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                'ElitesCircle',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.primary,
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
                                    backgroundColor: theme.colorScheme.primaryContainer,
                                    child: Text(
                                      user?.email?.substring(0, 1).toUpperCase() ?? 'S',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      user?.email ?? 'Student',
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
