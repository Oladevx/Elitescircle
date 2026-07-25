import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_mentor_app/core/router/route_names.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';
import 'package:kingdom_mentor_app/shared/layouts/responsive_layout.dart';
import 'package:kingdom_mentor_app/state/auth/auth_providers.dart';

/// Navigation shell for Admin users.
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
    (RouteNames.adminDashboard, 'Dashboard Overview', Icons.space_dashboard_outlined),
    (RouteNames.adminVerification, 'Verification Queue', Icons.verified_user_outlined),
    (RouteNames.adminUsers, 'User Management', Icons.manage_accounts_outlined),
    (RouteNames.adminPrograms, 'Programs Oversight', Icons.auto_stories_outlined),
    (RouteNames.adminPayments, 'Payments & Revenue', Icons.account_balance_outlined),
    (RouteNames.adminCommunity, 'Abuse Queue', Icons.report_problem_outlined),
    (RouteNames.adminEvents, 'Events Management', Icons.event_outlined),
    (RouteNames.adminAnalytics, 'Platform Analytics', Icons.analytics_outlined),
    (RouteNames.adminAuditLog, 'Audit Log', Icons.history_outlined),
    (RouteNames.adminSettings, 'Platform Settings', Icons.settings_outlined),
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
                                    backgroundColor: theme.colorScheme.errorContainer,
                                    child: Text(
                                      user?.email?.substring(0, 1).toUpperCase() ?? 'A',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      user?.email ?? 'Admin',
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
