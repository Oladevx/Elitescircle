import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_mentor_app/core/router/route_names.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/layouts/responsive_layout.dart';
import 'package:kingdom_mentor_app/state/auth/auth_providers.dart';

/// Navigation shell for Admin users with Drawer access on mobile.
class AdminShell extends ConsumerWidget {
  const AdminShell({
    required this.child,
    super.key,
  });

  final Widget child;

  static const _mobileDestinations = [
    (RouteNames.adminDashboard, 'Overview', Icons.space_dashboard_outlined, Icons.space_dashboard_rounded),
    (RouteNames.adminVerification, 'Queue', Icons.verified_user_outlined, Icons.verified_user_rounded),
    (RouteNames.adminUsers, 'Users', Icons.manage_accounts_outlined, Icons.manage_accounts_rounded),
    (RouteNames.adminPayments, 'Payments', Icons.account_balance_outlined, Icons.account_balance_rounded),
    (RouteNames.adminAuditLog, 'Audit Log', Icons.history_outlined, Icons.history_rounded),
  ];

  static const _allDestinations = [
    (RouteNames.adminDashboard, 'Dashboard Overview', Icons.space_dashboard_outlined, Icons.space_dashboard_rounded),
    (RouteNames.adminVerification, 'Verification Queue', Icons.verified_user_outlined, Icons.verified_user_rounded),
    (RouteNames.adminUsers, 'User Management', Icons.manage_accounts_outlined, Icons.manage_accounts_rounded),
    (RouteNames.adminPrograms, 'Programs Oversight', Icons.auto_stories_outlined, Icons.auto_stories_rounded),
    (RouteNames.adminPayments, 'Payments & Revenue', Icons.account_balance_outlined, Icons.account_balance_rounded),
    (RouteNames.adminCommunity, 'Abuse Queue', Icons.report_problem_outlined, Icons.report_problem_rounded),
    (RouteNames.adminEvents, 'Events Management', Icons.event_outlined, Icons.event_rounded),
    (RouteNames.adminAnalytics, 'Platform Analytics', Icons.analytics_outlined, Icons.analytics_rounded),
    (RouteNames.adminAuditLog, 'Audit Log', Icons.history_outlined, Icons.history_rounded),
    (RouteNames.adminSettings, 'Platform Settings', Icons.settings_outlined, Icons.settings_rounded),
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
              Icon(Icons.admin_panel_settings_rounded, color: theme.colorScheme.error, size: 24),
              const SizedBox(width: 8),
              const Text('Admin Console', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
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
                decoration: BoxDecoration(color: theme.colorScheme.errorContainer),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: theme.colorScheme.error,
                      child: Text(
                        user?.email?.substring(0, 1).toUpperCase() ?? 'A',
                        style: TextStyle(color: theme.colorScheme.onError, fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Admin Console', style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.onErrorContainer)),
                          Text(user?.email ?? 'Admin', style: TextStyle(fontSize: 12, color: theme.colorScheme.onErrorContainer.withValues(alpha: 0.8)), overflow: TextOverflow.ellipsis),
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
                      leading: Icon(isSelected ? item.$4 : item.$3, color: isSelected ? theme.colorScheme.error : null),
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
                        Icon(Icons.admin_panel_settings_rounded, color: theme.colorScheme.error, size: 28),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Admin Console',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.error,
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
                            color: isSelected ? theme.colorScheme.errorContainer : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: ListTile(
                            dense: true,
                            leading: Icon(
                              isSelected ? item.$4 : item.$3,
                              color: isSelected ? theme.colorScheme.onErrorContainer : theme.colorScheme.onSurfaceVariant,
                              size: 20,
                            ),
                            title: Text(
                              item.$2,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? theme.colorScheme.onErrorContainer : theme.colorScheme.onSurface,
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
                          backgroundColor: theme.colorScheme.errorContainer,
                          child: Text(
                            user?.email?.substring(0, 1).toUpperCase() ?? 'A',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            user?.email ?? 'Admin',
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
