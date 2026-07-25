import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/router/route_names.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/layouts/responsive_layout.dart';
import 'package:elites_circle_app/shared/widgets/ec_command_palette.dart';
import 'package:elites_circle_app/state/auth/auth_providers.dart';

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
    final isDark = theme.brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider);
    final location = GoRouterState.of(context).matchedLocation;

    final sidebarBg = isDark ? const Color(0xFF08090A) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? AppTheme.dividerDark : AppTheme.dividerLight;

    return ResponsiveLayout(
      mobile: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 24,
                  height: 24,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Icon(Icons.church_rounded, color: theme.colorScheme.primary, size: 24),
                ),
              ),
              const SizedBox(width: 8),
              const Text('ElitesCircle', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.search_rounded),
              tooltip: 'Quick Command Search (⌘K)',
              onPressed: () => ECCommandPalette.show(context),
            ),
            IconButton(
              icon: const Icon(Icons.logout_rounded),
              tooltip: 'Sign Out',
              onPressed: () => ref.read(authStateNotifierProvider.notifier).signOut(),
            ),
          ],
        ),
        drawer: Drawer(
          backgroundColor: sidebarBg,
          child: Column(
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: isDark ? const Color(0xFF14151B) : theme.colorScheme.primaryContainer),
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
                          Text('ElitesCircle', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : theme.colorScheme.onPrimaryContainer)),
                          Text(user?.email ?? 'Student', style: TextStyle(fontSize: 12, color: (isDark ? Colors.white : theme.colorScheme.onPrimaryContainer).withValues(alpha: 0.8)), overflow: TextOverflow.ellipsis),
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
              width: 250,
              color: sidebarBg,
              child: Column(
                children: [
                  // App Brand & Logo Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            'assets/images/logo.png',
                            width: 28,
                            height: 28,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.church_rounded, color: theme.colorScheme.primary, size: 18),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm + 2),
                        Text(
                          'ElitesCircle',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Raycast Quick Search Button (⌘K)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: InkWell(
                      onTap: () => ECCommandPalette.show(context),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF14151B) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: borderColor, width: 1),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search_rounded,
                              size: 16,
                              color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Search / Command',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1C1D24) : const Color(0xFFE2E8F0),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '⌘K',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),
                  Divider(height: 1, color: borderColor),

                  // Sidebar Navigation Items
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                      itemCount: _allDestinations.length,
                      itemBuilder: (context, index) {
                        final item = _allDestinations[index];
                        final isSelected = location.startsWith(item.$1);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 2),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (isDark ? const Color(0xFF14151B) : const Color(0xFFE2E8F0))
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            border: isSelected
                                ? Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.3), width: 1)
                                : null,
                          ),
                          child: ListTile(
                            dense: true,
                            horizontalTitleGap: 8,
                            leading: Icon(
                              isSelected ? item.$4 : item.$3,
                              color: isSelected ? const Color(0xFF6366F1) : (isDark ? const Color(0xFF64748B) : const Color(0xFF64748B)),
                              size: 18,
                            ),
                            title: Text(
                              item.$2,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                color: isSelected
                                    ? (isDark ? Colors.white : AppTheme.onBackgroundLight)
                                    : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569)),
                              ),
                            ),
                            onTap: () => context.go(item.$1),
                          ),
                        );
                      },
                    ),
                  ),

                  Divider(height: 1, color: borderColor),

                  // User Profile Bar Footer
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: const Color(0xFF6366F1).withValues(alpha: 0.2),
                          child: Text(
                            user?.email?.substring(0, 1).toUpperCase() ?? 'S',
                            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF6366F1)),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            user?.email ?? 'Student',
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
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
            VerticalDivider(width: 1, thickness: 1, color: borderColor),
            Expanded(child: SafeArea(child: child)),
          ],
        ),
      ),
    );
  }
}

