import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/layouts/responsive_layout.dart';
import 'package:elites_circle_app/shared/widgets/ec_command_palette.dart';
import 'package:elites_circle_app/state/auth/auth_providers.dart';

/// Premium 2026 Student navigation shell.
/// Royal Purple + Kingdom Gold palette, glass bottom nav, obsidian sidebar.
class StudentShell extends ConsumerStatefulWidget {
  const StudentShell({required this.child, super.key});
  final Widget child;

  @override
  ConsumerState<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends ConsumerState<StudentShell>
    with TickerProviderStateMixin {
  static const _mobileDestinations = [
    (RouteNames.studentHome, 'Home', Icons.home_outlined, Icons.home_rounded),
    (RouteNames.studentMentors, 'Mentors', Icons.people_outline, Icons.people_rounded),
    (RouteNames.studentPrograms, 'Learning', Icons.school_outlined, Icons.school_rounded),
    (RouteNames.studentPrayerRoom, 'Prayer', Icons.volunteer_activism_outlined, Icons.volunteer_activism_rounded),
    (RouteNames.studentProfile, 'Profile', Icons.person_outline, Icons.person_rounded),
  ];

  static const _allDestinations = [
    (RouteNames.studentHome, 'Overview', Icons.home_outlined, Icons.home_rounded),
    (RouteNames.studentMentors, 'Find Mentors', Icons.people_outline, Icons.people_rounded),
    (RouteNames.studentPrograms, 'My Programs', Icons.school_outlined, Icons.school_rounded),
    (RouteNames.studentPrayerRoom, 'Prayer Room', Icons.volunteer_activism_outlined, Icons.volunteer_activism_rounded),
    (RouteNames.studentBookings, 'Consultations', Icons.calendar_month_outlined, Icons.calendar_month_rounded),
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider);
    final location = GoRouterState.of(context).matchedLocation;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;

    return ResponsiveLayout(
      mobile: _MobileShell(
        child: widget.child,
        destinations: _mobileDestinations,
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (i) {
          HapticFeedback.selectionClick();
          context.go(_mobileDestinations[i].$1);
        },
        isDark: isDark,
        primary: primary,
        user: user,
        allDestinations: _allDestinations,
        location: location,
        onSignOut: () => ref.read(authStateNotifierProvider.notifier).signOut(),
      ),
      desktop: _DesktopShell(
        child: widget.child,
        allDestinations: _allDestinations,
        location: location,
        isDark: isDark,
        primary: primary,
        user: user,
        onSignOut: () => ref.read(authStateNotifierProvider.notifier).signOut(),
        roleLabel: 'Student',
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Mobile Shell with glassmorphic bottom navigation bar
// ─────────────────────────────────────────────────────────────────────────────
class _MobileShell extends StatelessWidget {
  const _MobileShell({
    required this.child,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.isDark,
    required this.primary,
    required this.user,
    required this.allDestinations,
    required this.location,
    required this.onSignOut,
  });

  final Widget child;
  final List<(String, String, IconData, IconData)> destinations;
  final List<(String, String, IconData, IconData)> allDestinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final bool isDark;
  final Color primary;
  final dynamic user;
  final String location;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // allows content to go under bottom nav
      backgroundColor:
          isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
      appBar: _ECAppBar(
        isDark: isDark,
        primary: primary,
        onSearch: () => ECCommandPalette.show(context),
        onSignOut: onSignOut,
      ),
      drawer: _ECDrawer(
        isDark: isDark,
        primary: primary,
        user: user,
        allDestinations: allDestinations,
        location: location,
        onSignOut: onSignOut,
      ),
      body: child,
      bottomNavigationBar: _GlassBottomNav(
        destinations: destinations,
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        isDark: isDark,
        primary: primary,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Glass bottom navigation bar
// ─────────────────────────────────────────────────────────────────────────────
class _GlassBottomNav extends StatelessWidget {
  const _GlassBottomNav({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.isDark,
    required this.primary,
  });

  final List<(String, String, IconData, IconData)> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 64 + bottomPad,
          padding: EdgeInsets.only(bottom: bottomPad),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF0E0B18).withValues(alpha: 0.88)
                : Colors.white.withValues(alpha: 0.92),
            border: Border(
              top: BorderSide(
                color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(destinations.length, (i) {
              final dest = destinations[i];
              final isSelected = i == selectedIndex;
              return _NavItem(
                icon: dest.$3,
                selectedIcon: dest.$4,
                label: dest.$2,
                isSelected: isSelected,
                primary: primary,
                isDark: isDark,
                onTap: () => onDestinationSelected(i),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isSelected,
    required this.primary,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool isSelected;
  final Color primary;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fgColor = isSelected
        ? primary
        : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        height: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? primary.withValues(alpha: isDark ? 0.18 : 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: AnimatedScale(
                scale: isSelected ? 1.1 : 1.0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: Icon(isSelected ? selectedIcon : icon,
                    size: 22, color: fgColor),
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: fgColor,
              ),
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom App Bar
// ─────────────────────────────────────────────────────────────────────────────
class _ECAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ECAppBar({
    required this.isDark,
    required this.primary,
    required this.onSearch,
    required this.onSignOut,
  });

  final bool isDark;
  final Color primary;
  final VoidCallback onSearch;
  final VoidCallback onSignOut;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 56 + MediaQuery.of(context).padding.top,
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF07060D).withValues(alpha: 0.9)
                : Colors.white.withValues(alpha: 0.9),
            border: Border(
              bottom: BorderSide(
                color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight,
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              Builder(builder: (ctx) => IconButton(
                icon: Icon(Icons.menu_rounded,
                    color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight,
                    size: 22),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              )),
              // Logo + Brand
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  gradient: AppGradients.royalPurple,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(Icons.brightness_high_rounded,
                    color: Colors.white, size: 16),
              ),
              const SizedBox(width: 8),
              Text(
                'ElitesCircle',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight,
                ),
              ),
              const Spacer(),
              // Search icon
              IconButton(
                icon: Icon(Icons.search_rounded,
                    color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight,
                    size: 22),
                tooltip: 'Quick Search (⌘K)',
                onPressed: onSearch,
              ),
              IconButton(
                icon: Icon(Icons.logout_rounded,
                    color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight,
                    size: 20),
                tooltip: 'Sign Out',
                onPressed: onSignOut,
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Premium Drawer
// ─────────────────────────────────────────────────────────────────────────────
class _ECDrawer extends StatelessWidget {
  const _ECDrawer({
    required this.isDark,
    required this.primary,
    required this.user,
    required this.allDestinations,
    required this.location,
    required this.onSignOut,
  });

  final bool isDark;
  final Color primary;
  final dynamic user;
  final List<(String, String, IconData, IconData)> allDestinations;
  final String location;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final initial = user?.email?.substring(0, 1).toUpperCase() ?? 'S';
    final email = user?.email ?? 'Student';

    return Drawer(
      backgroundColor: isDark ? const Color(0xFF0E0B18) : Colors.white,
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              right: 16,
              bottom: 16,
            ),
            decoration: BoxDecoration(
              gradient: AppGradients.royalPurple,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3), width: 1),
                  ),
                  child: Center(
                    child: Text(initial,
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ElitesCircle',
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                      const SizedBox(height: 2),
                      Text(email,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.75))),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Nav items
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              itemCount: allDestinations.length,
              itemBuilder: (context, index) {
                final item = allDestinations[index];
                final isSelected = location.startsWith(item.$1);
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(bottom: 2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? primary.withValues(alpha: isDark ? 0.15 : 0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: isSelected
                        ? Border.all(
                            color: primary.withValues(alpha: 0.25), width: 1)
                        : null,
                  ),
                  child: ListTile(
                    dense: true,
                    horizontalTitleGap: 10,
                    leading: Icon(
                      isSelected ? item.$4 : item.$3,
                      color: isSelected
                          ? primary
                          : (isDark
                              ? AppTheme.onSurfaceDark
                              : AppTheme.onSurfaceLight),
                      size: 19,
                    ),
                    title: Text(
                      item.$2,
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected
                            ? (isDark
                                ? Colors.white
                                : AppTheme.onBackgroundLight)
                            : (isDark
                                ? AppTheme.onSurfaceDark
                                : AppTheme.onSurfaceLight),
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      context.go(item.$1);
                    },
                  ),
                );
              },
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(
                  top: BorderSide(
                      color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight)),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: AppGradients.electricPurple,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Center(
                    child: Text(initial,
                        style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(email,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? AppTheme.onSurfaceDark
                              : AppTheme.onSurfaceLight)),
                ),
                IconButton(
                  icon: Icon(Icons.logout_rounded,
                      size: 18,
                      color: isDark
                          ? AppTheme.onSurfaceDark
                          : AppTheme.onSurfaceLight),
                  tooltip: 'Sign Out',
                  onPressed: onSignOut,
                ),
              ],
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Desktop Shell with obsidian sidebar
// ─────────────────────────────────────────────────────────────────────────────
class _DesktopShell extends StatelessWidget {
  const _DesktopShell({
    required this.child,
    required this.allDestinations,
    required this.location,
    required this.isDark,
    required this.primary,
    required this.user,
    required this.onSignOut,
    required this.roleLabel,
  });

  final Widget child;
  final List<(String, String, IconData, IconData)> allDestinations;
  final String location;
  final bool isDark;
  final Color primary;
  final dynamic user;
  final VoidCallback onSignOut;
  final String roleLabel;

  @override
  Widget build(BuildContext context) {
    final initial = user?.email?.substring(0, 1).toUpperCase() ?? 'S';
    final email = user?.email ?? 'Student';

    final sidebarBorder = isDark ? AppTheme.dividerDark : AppTheme.dividerLight;
    final sidebarBg = isDark ? const Color(0xFF0A0714) : const Color(0xFFFAF8FF);

    return Scaffold(
      backgroundColor:
          isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
      body: Row(
        children: [
          // ── Sidebar ─────────────────────────────────────────────────────
          Container(
            width: 240,
            color: sidebarBg,
            child: Column(
              children: [
                // Brand header
                Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border(
                        bottom: BorderSide(color: sidebarBorder, width: 0.5)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          gradient: AppGradients.royalPurple,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: const Icon(Icons.brightness_high_rounded,
                            color: Colors.white, size: 15),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'ElitesCircle',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: isDark
                              ? AppTheme.onBackgroundDark
                              : AppTheme.onBackgroundLight,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          gradient: AppGradients.electricPurple,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(roleLabel,
                            style: GoogleFonts.inter(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                letterSpacing: 0.3)),
                      ),
                    ],
                  ),
                ),

                // Search bar
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: GestureDetector(
                    onTap: () => ECCommandPalette.show(context),
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF16112A)
                            : const Color(0xFFF0EDFF),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: sidebarBorder, width: 0.5),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search_rounded,
                              size: 14,
                              color: isDark
                                  ? AppTheme.onSurfaceDark
                                  : AppTheme.onSurfaceLight),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text('Quick search...',
                                style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: isDark
                                        ? AppTheme.onSurfaceDark.withValues(alpha: 0.5)
                                        : AppTheme.onSurfaceLight.withValues(alpha: 0.5))),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1F1840)
                                  : const Color(0xFFE9E4FF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text('⌘K',
                                style: GoogleFonts.jetBrainsMono(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppTheme.onSurfaceDark
                                        : AppTheme.onSurfaceLight)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Nav items
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        vertical: 4, horizontal: 8),
                    itemCount: allDestinations.length,
                    itemBuilder: (context, i) {
                      final item = allDestinations[i];
                      final isSelected = location.startsWith(item.$1);
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(bottom: 1),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? primary.withValues(
                                  alpha: isDark ? 0.15 : 0.08)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: ListTile(
                          dense: true,
                          horizontalTitleGap: 8,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 0),
                          leading: Icon(
                            isSelected ? item.$4 : item.$3,
                            size: 17,
                            color: isSelected
                                ? primary
                                : (isDark
                                    ? AppTheme.onSurfaceDark
                                    : AppTheme.onSurfaceLight),
                          ),
                          title: Text(
                            item.$2,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: isSelected
                                  ? (isDark
                                      ? Colors.white
                                      : AppTheme.onBackgroundLight)
                                  : (isDark
                                      ? AppTheme.onSurfaceDark
                                      : AppTheme.onSurfaceLight),
                            ),
                          ),
                          onTap: () => context.go(item.$1),
                        ),
                      );
                    },
                  ),
                ),

                // Footer
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    border: Border(
                        top:
                            BorderSide(color: sidebarBorder, width: 0.5)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          gradient: AppGradients.electricPurple,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Center(
                          child: Text(initial,
                              style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(email,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? AppTheme.onSurfaceDark
                                    : AppTheme.onSurfaceLight)),
                      ),
                      IconButton(
                        icon: Icon(Icons.logout_rounded,
                            size: 16,
                            color: isDark
                                ? AppTheme.onSurfaceDark
                                : AppTheme.onSurfaceLight),
                        tooltip: 'Sign Out',
                        onPressed: onSignOut,
                        constraints: const BoxConstraints(
                            minWidth: 32, minHeight: 32),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          VerticalDivider(width: 0.5, thickness: 0.5, color: sidebarBorder),
          Expanded(
            child: SafeArea(
              bottom: false,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
