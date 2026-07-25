import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_mentor_app/core/router/route_names.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/layouts/responsive_layout.dart';
import 'package:kingdom_mentor_app/state/auth/auth_providers.dart';

/// Navigation shell for Student users with Drawer access on mobile.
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
    (RouteNames.studentHome, 'Home', Icons.home_outlined, Icons.home_rounded),
    (RouteNames.studentMentors, 'Find Mentors', Icons.people_outline, Icons.people_rounded),
    (RouteNames.studentPrograms, 'My Programs', Icons.school_outlined, Icons.school_rounded),
    (RouteNames.studentPrayerRoom, 'Prayer Room', Icons.volunteer_activism_outlined, Icons.volunteer_activism_rounded),
    (RouteNames.studentBookings, 'My Consultations', Icons.calendar_month_outlined, Icons.calendar_month_rounded),
    (RouteNames.studentStore, 'Digital Store', Icons.storefront_outlined, Icons.storefront_rounded),
    (RouteNames.studentEvents, 'Events', Icons.event_outlined, Icons.event_rounded),
    (RouteNames.studentNotifications, 'Notifications', Icons.notifications_outlined, Icons.notifications_rounded),
    (RouteNames.studentProfile, 'My Profile', Icons.person_outline, Icons.person_rounded),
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
              Icon(Icons.church_rounded, color: theme.colorScheme.primary, size: 24),
              const SizedBox(width: 8),
              const Text('ElitesCircle', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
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
                decoration: BoxDecoration(color: theme.colorScheme.primaryContainer),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: theme.colorScheme.primary,
                      child: Text(
                        user?.email?.substring(0, 1).toUpperCase() ?? 'S',
                        style: TextStyle(color: theme.colorScheme.onPrimary, fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ElitesCircle', style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.onPrimaryContainer)),
                          Text(user?.email ?? 'Student', style: TextStyle(fontSize: 12, color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.8)), overflow: TextOverflow.ellipsis),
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
                      leading: Icon(isSelected ? item.$4 : item.$3, color: isSelected ? theme.colorScheme.primary : null),
                      title: Text(item.$2, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                      selected: isSelected,
                      onTap: () {
                        Navigator.of(context).pop();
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
    errorBuilder: (context, error, stackTrace) => Icon(Icons.church_rounded, color: theme.colorScheme.primary, size: 28),
  ),
),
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
                            color: isSelected ? theme.colorScheme.primaryContainer : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: ListTile(
                            dense: true,
                            leading: Icon(
                              isSelected ? item.$4 : item.$3,
                              color: isSelected ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurfaceVariant,
                              size: 20,
                            ),
                            title: Text(
                              item.$2,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurface,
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
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Text(
                            user?.email?.substring(0, 1).toUpperCase() ?? 'S',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            user?.email ?? 'Student',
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
