import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';

class NavDestinationItem {
  const NavDestinationItem({
    required this.route,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.sectionHeader,
  });

  final String route;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String? sectionHeader;
}

/// Premium 2026 desktop navigation sidebar — Royal Purple + Kingdom Gold.
class AppNavigationSidebar extends StatelessWidget {
  const AppNavigationSidebar({
    required this.destinations,
    required this.portalTitle,
    required this.portalBadge,
    required this.userEmail,
    required this.onSignOut,
    super.key,
  });

  final List<NavDestinationItem> destinations;
  final String portalTitle;
  final String portalBadge;
  final String userEmail;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final location = GoRouterState.of(context).matchedLocation;
    final primary = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final sidebarBorder = isDark ? AppTheme.dividerDark : AppTheme.dividerLight;
    final initial = userEmail.isNotEmpty ? userEmail[0].toUpperCase() : 'U';

    return Container(
      width: 240,
      color: isDark ? const Color(0xFF0A0714) : const Color(0xFFFAF8FF),
      child: Column(
        children: [
          // ── Brand Header ─────────────────────────────────────────
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: sidebarBorder, width: 0.5)),
            ),
            child: Row(
              children: [
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(gradient: AppGradients.royalPurple, borderRadius: BorderRadius.circular(7)),
                  child: const Icon(Icons.brightness_high_rounded, color: Colors.white, size: 15),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(portalTitle, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: -0.3, color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(gradient: AppGradients.electricPurple, borderRadius: BorderRadius.circular(AppRadius.full)),
                  child: Text(portalBadge, style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 0.3)),
                ),
              ],
            ),
          ),

          // ── Nav Items ────────────────────────────────────────────
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              itemCount: destinations.length,
              itemBuilder: (context, index) {
                final item = destinations[index];
                final isSelected = location.startsWith(item.route);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.sectionHeader != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 14, 10, 4),
                        child: Text(item.sectionHeader!.toUpperCase(),
                          style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 0.9,
                            color: primary.withValues(alpha: 0.7)),
                        ),
                      ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(bottom: 1),
                      decoration: BoxDecoration(
                        color: isSelected ? primary.withValues(alpha: isDark ? 0.15 : 0.08) : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        hoverColor: primary.withValues(alpha: 0.06),
                        onTap: () => context.go(item.route),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          child: Row(
                            children: [
                              Icon(isSelected ? item.selectedIcon : item.icon, size: 17,
                                color: isSelected ? primary : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(item.label, style: GoogleFonts.inter(fontSize: 13,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                  color: isSelected ? (isDark ? Colors.white : AppTheme.onBackgroundLight) : (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // ── Footer ───────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: sidebarBorder, width: 0.5))),
            child: Row(
              children: [
                Container(
                  width: 30, height: 30,
                  decoration: BoxDecoration(gradient: AppGradients.electricPurple, borderRadius: BorderRadius.circular(AppRadius.sm)),
                  child: Center(child: Text(initial, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white))),
                ),
                const SizedBox(width: 8),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(userEmail, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight)),
                    const SizedBox(height: 1),
                    Row(children: [
                      Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF34D399), shape: BoxShape.circle)),
                      const SizedBox(width: 4),
                      Text('Online', style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF34D399), fontWeight: FontWeight.w500)),
                    ]),
                  ],
                )),
                IconButton(
                  icon: Icon(Icons.logout_rounded, size: 16, color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight),
                  tooltip: 'Sign Out', onPressed: onSignOut,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
