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

/// Premium 2026 Mentor navigation shell with Mentor Console aesthetic.
class MentorShell extends ConsumerWidget {
  const MentorShell({required this.child, super.key});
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
      label: 'Programs',
      icon: Icons.auto_stories_outlined,
      selectedIcon: Icons.auto_stories_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.mentorCohorts,
      label: 'Cohorts',
      icon: Icons.date_range_outlined,
      selectedIcon: Icons.date_range_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.mentorStudents,
      label: 'Students',
      icon: Icons.groups_outlined,
      selectedIcon: Icons.groups_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.mentorLearning,
      label: 'Curriculum',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.mentorLiveSessions,
      label: 'Live Rooms',
      icon: Icons.video_camera_front_outlined,
      selectedIcon: Icons.video_camera_front_rounded,
      sectionHeader: 'Live Engagement',
    ),
    NavDestinationItem(
      route: RouteNames.mentorBooking,
      label: '1-on-1 Sessions',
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
      label: 'Community',
      icon: Icons.forum_outlined,
      selectedIcon: Icons.forum_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.mentorPayouts,
      label: 'Payouts',
      icon: Icons.payments_outlined,
      selectedIcon: Icons.payments_rounded,
      sectionHeader: 'Finance & Analytics',
    ),
    NavDestinationItem(
      route: RouteNames.mentorAnalytics,
      label: 'Analytics',
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights_rounded,
    ),
    NavDestinationItem(
      route: RouteNames.mentorProfile,
      label: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  static const _mobileTabs = [
    (RouteNames.mentorDashboard, 'Console', Icons.dashboard_outlined, Icons.dashboard_rounded),
    (RouteNames.mentorPrograms, 'Programs', Icons.auto_stories_outlined, Icons.auto_stories_rounded),
    (RouteNames.mentorStudents, 'Students', Icons.groups_outlined, Icons.groups_rounded),
    (RouteNames.mentorPayouts, 'Payouts', Icons.payments_outlined, Icons.payments_rounded),
    (RouteNames.mentorProfile, 'Profile', Icons.person_outline, Icons.person_rounded),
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
    final isDark = theme.brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider);
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final selectedBottomIndex = _calculateBottomNavIndex(context);
    final location = GoRouterState.of(context).matchedLocation;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return ResponsiveLayout(
      mobile: Scaffold(
        extendBody: true,
        backgroundColor: isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
        appBar: _MentorAppBar(isDark: isDark, primary: primary,
            onSignOut: () => ref.read(authStateNotifierProvider.notifier).signOut()),
        drawer: _MentorDrawer(
          isDark: isDark, primary: primary, user: user,
          destinations: _destinations, location: location,
          onSignOut: () => ref.read(authStateNotifierProvider.notifier).signOut(),
        ),
        body: child,
        bottomNavigationBar: _MentorBottomNav(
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
              portalBadge: 'MENTOR',
              userEmail: user?.email ?? 'Mentor',
              onSignOut: () => ref.read(authStateNotifierProvider.notifier).signOut(),
            ),
            Expanded(child: SafeArea(bottom: false, child: child)),
          ],
        ),
      ),
    );
  }
}

class _MentorAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _MentorAppBar({required this.isDark, required this.primary, required this.onSignOut});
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
              ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Image.asset('assets/images/logo.png', width: 28, height: 28, fit: BoxFit.cover),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ElitesCircle', maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: -0.3, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                    Text('Mentor Console', maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w500, color: primary, letterSpacing: 0.3)),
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

class _MentorBottomNav extends StatelessWidget {
  const _MentorBottomNav({required this.tabs, required this.selectedIndex, required this.isDark, required this.primary, required this.bottomPad, required this.onTap});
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
              final fg = isSelected ? primary : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight);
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
                          color: isSelected ? primary.withValues(alpha: isDark ? 0.18 : 0.1) : Colors.transparent,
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

class _MentorDrawer extends StatelessWidget {
  const _MentorDrawer({required this.isDark, required this.primary, required this.user, required this.destinations, required this.location, required this.onSignOut});
  final bool isDark;
  final Color primary;
  final dynamic user;
  final List<NavDestinationItem> destinations;
  final String location;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final email = (user?.email as String?) ?? 'Mentor';
    final initial = email.isEmpty ? 'M' : email.substring(0, 1).toUpperCase();
    return Drawer(
      backgroundColor: isDark ? const Color(0xFF0E0B18) : Colors.white,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 16, left: 16, right: 16, bottom: 16),
            decoration: BoxDecoration(gradient: AppGradients.royalPurple),
            child: Row(
              children: [
                Container(width: 44, height: 44,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(AppRadius.md), border: Border.all(color: Colors.white.withValues(alpha: 0.3))),
                  child: Center(child: Text(initial, style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white))),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Mentor Console', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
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
                        child: Text(item.sectionHeader!, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: primary, letterSpacing: 0.8)),
                      ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(bottom: 1),
                      decoration: BoxDecoration(
                        color: isSelected ? primary.withValues(alpha: isDark ? 0.15 : 0.08) : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: isSelected ? Border.all(color: primary.withValues(alpha: 0.25)) : null,
                      ),
                      child: ListTile(
                        dense: true, horizontalTitleGap: 10,
                        leading: Icon(isSelected ? item.selectedIcon : item.icon, color: isSelected ? primary : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight), size: 19),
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
              Container(width: 32, height: 32, decoration: BoxDecoration(gradient: AppGradients.electricPurple, borderRadius: BorderRadius.circular(AppRadius.sm)),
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
