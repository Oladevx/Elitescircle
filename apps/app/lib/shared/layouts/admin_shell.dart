import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/layouts/responsive_layout.dart';
import 'package:elites_circle_app/shared/navigation/app_navigation_sidebar.dart';
import 'package:elites_circle_app/state/auth/auth_providers.dart';

/// Premium 2026 Admin Command Center Navigation Shell.
class AdminShell extends ConsumerWidget {
  const AdminShell({required this.child, super.key});
  final Widget child;

  static const List<NavDestinationItem> _destinations = [
    NavDestinationItem(
      route: RouteNames.adminDashboard,
      label: 'Command Center',
      icon: Icons.space_dashboard_outlined,
      selectedIcon: Icons.space_dashboard_rounded,
      sectionHeader: 'Operations',
    ),
    NavDestinationItem(
      route: RouteNames.adminVerification,
      label: 'Verification Queue',
      icon: Icons.verified_user_outlined,
      selectedIcon: Icons.verified_user_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.adminUsers,
      label: 'User Management',
      icon: Icons.manage_accounts_outlined,
      selectedIcon: Icons.manage_accounts_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.adminPrograms,
      label: 'Programs Oversight',
      icon: Icons.auto_stories_outlined,
      selectedIcon: Icons.auto_stories_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.adminPayments,
      label: 'Financial Audit',
      icon: Icons.account_balance_outlined,
      selectedIcon: Icons.account_balance_rounded,
      sectionHeader: 'Governance',
    ),
    NavDestinationItem(
      route: RouteNames.adminCommunity,
      label: 'Abuse & Moderation',
      icon: Icons.report_problem_outlined,
      selectedIcon: Icons.report_problem_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.adminEvents,
      label: 'Events Engine',
      icon: Icons.event_outlined,
      selectedIcon: Icons.event_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.adminAnalytics,
      label: 'Platform Telemetry',
      icon: Icons.analytics_outlined,
      selectedIcon: Icons.analytics_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.adminAuditLog,
      label: 'Security Audit Log',
      icon: Icons.history_outlined,
      selectedIcon: Icons.history_rounded,
      sectionHeader: 'System',
    ),
    NavDestinationItem(
      route: RouteNames.adminSettings,
      label: 'System Flags',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
    ),
  ];

  static const _mobileTabs = [
    (RouteNames.adminDashboard, 'Overview', Icons.space_dashboard_outlined, Icons.space_dashboard_rounded),
    (RouteNames.adminVerification, 'Queue', Icons.verified_user_outlined, Icons.verified_user_rounded),
    (RouteNames.adminUsers, 'Users', Icons.manage_accounts_outlined, Icons.manage_accounts_rounded),
    (RouteNames.adminPayments, 'Finance', Icons.account_balance_outlined, Icons.account_balance_rounded),
    (RouteNames.adminAuditLog, 'Audit', Icons.history_outlined, Icons.history_rounded),
  ];

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith(RouteNames.adminVerification)) return 1;
    if (location.startsWith(RouteNames.adminUsers)) return 2;
    if (location.startsWith(RouteNames.adminPayments)) return 3;
    if (location.startsWith(RouteNames.adminAuditLog)) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider);
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final selectedBottomIndex = _calculateSelectedIndex(context);
    final location = GoRouterState.of(context).matchedLocation;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return ResponsiveLayout(
      mobile: Scaffold(
        extendBody: true,
        backgroundColor: isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
        appBar: _AdminAppBar(isDark: isDark, primary: primary,
            onSignOut: () => ref.read(authStateNotifierProvider.notifier).signOut()),
        drawer: _AdminDrawer(
          isDark: isDark, primary: primary, user: user,
          destinations: _destinations, location: location,
          onSignOut: () => ref.read(authStateNotifierProvider.notifier).signOut(),
        ),
        body: child,
        bottomNavigationBar: _AdminBottomNav(
          tabs: _mobileTabs,
          selectedIndex: selectedBottomIndex,
          isDark: isDark,
          primary: primary,
          bottomPad: bottomPad,
          onTap: (i) {
            HapticFeedback.selectionClick();
            context.go(_mobileTabs[i].$1);
          },
        ),
      ),
      desktop: Scaffold(
        body: Row(
          children: [
            AppNavigationSidebar(
              destinations: _destinations,
              portalTitle: 'ElitesCircle',
              portalBadge: 'COMMAND',
              userEmail: user?.email ?? 'Admin',
              onSignOut: () => ref.read(authStateNotifierProvider.notifier).signOut(),
            ),
            Expanded(child: SafeArea(bottom: false, child: child)),
          ],
        ),
      ),
    );
  }
}

class _AdminAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _AdminAppBar({required this.isDark, required this.primary, required this.onSignOut});
  final bool isDark;
  final Color primary;
  final VoidCallback onSignOut;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 56 + topPad,
          padding: EdgeInsets.only(top: topPad),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF07060D).withValues(alpha: 0.9) : Colors.white.withValues(alpha: 0.9),
            border: Border(bottom: BorderSide(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight, width: 0.5)),
          ),
          child: Row(
            children: [
              Builder(builder: (ctx) => IconButton(
                icon: Icon(Icons.menu_rounded, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight, size: 22),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              )),
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(color: const Color(0xFFDC2626), borderRadius: BorderRadius.circular(7)),
                child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ElitesCircle', maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: -0.3, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                    Text('Admin Command Center', maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFFDC2626), letterSpacing: 0.3)),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.logout_rounded, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight, size: 20),
                tooltip: 'Sign Out', onPressed: onSignOut,
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminBottomNav extends StatelessWidget {
  const _AdminBottomNav({required this.tabs, required this.selectedIndex, required this.isDark, required this.primary, required this.bottomPad, required this.onTap});
  final List<(String, String, IconData, IconData)> tabs;
  final int selectedIndex;
  final bool isDark;
  final Color primary;
  final double bottomPad;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 64 + bottomPad,
          padding: EdgeInsets.only(bottom: bottomPad),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0E0B18).withValues(alpha: 0.88) : Colors.white.withValues(alpha: 0.92),
            border: Border(top: BorderSide(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight, width: 0.5)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(tabs.length, (i) {
              final t = tabs[i];
              final isSelected = i == selectedIndex;
              final fg = isSelected ? const Color(0xFFDC2626) : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight);
              return GestureDetector(
                onTap: () => onTap(i),
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 64, height: 64,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFDC2626).withValues(alpha: isDark ? 0.18 : 0.1) : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Icon(isSelected ? t.$4 : t.$3, size: 22, color: fg),
                      ),
                      const SizedBox(height: 2),
                      Text(t.$2, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(fontSize: 10, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400, color: fg)),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _AdminDrawer extends StatelessWidget {
  const _AdminDrawer({required this.isDark, required this.primary, required this.user, required this.destinations, required this.location, required this.onSignOut});
  final bool isDark;
  final Color primary;
  final dynamic user;
  final List<NavDestinationItem> destinations;
  final String location;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final email = (user?.email as String?) ?? 'Admin';
    final initial = email.isEmpty ? 'A' : email.substring(0, 1).toUpperCase();
    return Drawer(
      backgroundColor: isDark ? const Color(0xFF0E0B18) : Colors.white,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 16, left: 16, right: 16, bottom: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF991B1B), Color(0xFFDC2626)]),
            ),
            child: Row(
              children: [
                Container(width: 44, height: 44,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(AppRadius.md), border: Border.all(color: Colors.white.withValues(alpha: 0.3))),
                  child: Center(child: Text(initial, style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white))),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Admin Command Center', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                  Text(email, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withValues(alpha: 0.75))),
                ])),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              itemCount: destinations.length,
              itemBuilder: (context, i) {
                final item = destinations[i];
                final isSelected = location.startsWith(item.route);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.sectionHeader != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                        child: Text(item.sectionHeader!, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFFDC2626), letterSpacing: 0.8)),
                      ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(bottom: 1),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFDC2626).withValues(alpha: isDark ? 0.15 : 0.08) : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: ListTile(
                        dense: true, horizontalTitleGap: 10,
                        leading: Icon(isSelected ? item.selectedIcon : item.icon, color: isSelected ? const Color(0xFFDC2626) : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight), size: 19),
                        title: Text(item.label, style: GoogleFonts.inter(fontSize: 13.5, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400, color: isSelected ? (isDark ? Colors.white : AppTheme.onBackgroundLight) : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight))),
                        onTap: () { Navigator.of(context).pop(); context.go(item.route); },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight))),
            child: Row(children: [
              Container(width: 32, height: 32, decoration: BoxDecoration(color: const Color(0xFFDC2626), borderRadius: BorderRadius.circular(AppRadius.sm)),
                child: Center(child: Text(initial, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)))),
              const SizedBox(width: 8),
              Expanded(child: Text(email, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight))),
              IconButton(icon: Icon(Icons.logout_rounded, size: 18, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight), tooltip: 'Sign Out', onPressed: onSignOut),
            ]),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
