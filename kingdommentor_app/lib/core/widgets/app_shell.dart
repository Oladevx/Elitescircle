import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdommentor_app/core/theme/app_theme.dart';
import 'package:kingdommentor_app/features/auth/providers/auth_provider.dart';
import 'package:kingdommentor_app/features/auth/providers/profile_provider.dart';

/// Navigation shell that wraps all main app screens.
/// Desktop: persistent left sidebar with navigation rail.
/// Mobile: bottom navigation bar with key routes.
class AppShell extends ConsumerStatefulWidget {
  final Widget child;
  final String location;

  const AppShell({super.key, required this.child, required this.location});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> with SingleTickerProviderStateMixin {
  bool _sidebarCollapsed = false;

  // ─── Nav Items ─────────────────────────────────────────────────────────
  static const List<_NavItem> _navItems = [
    _NavItem(label: 'Home',       icon: Icons.home_outlined,       activeIcon: Icons.home,              path: '/home'),
    _NavItem(label: 'Programs',   icon: Icons.menu_book_outlined,  activeIcon: Icons.menu_book,         path: '/discovery'),
    _NavItem(label: 'Dashboard',  icon: Icons.dashboard_outlined,  activeIcon: Icons.dashboard,         path: '/dashboard'),
    _NavItem(label: 'Events',     icon: Icons.event_outlined,      activeIcon: Icons.event,             path: '/events'),
    _NavItem(label: 'Prayer',     icon: Icons.volunteer_activism_outlined, activeIcon: Icons.volunteer_activism, path: '/prayer'),
    _NavItem(label: 'Store',      icon: Icons.shopping_bag_outlined, activeIcon: Icons.shopping_bag,    path: '/store'),
    _NavItem(label: 'AI Chat',    icon: Icons.psychology_outlined,  activeIcon: Icons.psychology,       path: '/ai/chat'),
  ];

  // Bottom nav items (mobile, 5 max)
  static const List<_NavItem> _bottomNavItems = [
    _NavItem(label: 'Home',      icon: Icons.home_outlined,       activeIcon: Icons.home,         path: '/home'),
    _NavItem(label: 'Programs',  icon: Icons.menu_book_outlined,  activeIcon: Icons.menu_book,    path: '/discovery'),
    _NavItem(label: 'Dashboard', icon: Icons.dashboard_outlined,  activeIcon: Icons.dashboard,    path: '/dashboard'),
    _NavItem(label: 'Prayer',    icon: Icons.volunteer_activism_outlined, activeIcon: Icons.volunteer_activism, path: '/prayer'),
    _NavItem(label: 'Profile',   icon: Icons.person_outline,      activeIcon: Icons.person,       path: '/profile'),
  ];

  bool _isActive(String path) {
    if (path == '/home' && (widget.location == '/' || widget.location == '/home')) return true;
    return widget.location.startsWith(path) && path != '/home';
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    return isDesktop ? _buildDesktop() : _buildMobile();
  }

  // ─── Desktop Layout ───────────────────────────────────────────────────
  Widget _buildDesktop() {
    final sidebarWidth = _sidebarCollapsed ? 72.0 : 240.0;

    return Scaffold(
      backgroundColor: AppTheme.deepNavy,
      body: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            width: sidebarWidth,
            child: _buildSidebar(),
          ),
          Expanded(child: widget.child),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    final profileAsync = ref.watch(currentUserProfileProvider);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceNavy,
        border: const Border(right: BorderSide(color: AppTheme.glassBorder, width: 1)),
      ),
      child: Column(
        children: [
          // ── Logo / Brand
          _buildSidebarHeader(),

          const SizedBox(height: 8),

          // ── Nav items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              children: _navItems.map((item) => _buildSidebarItem(item)).toList(),
            ),
          ),

          // ── Divider
          Divider(color: AppTheme.glassBorder.withOpacity(0.4), height: 1),

          // ── Profile
          _buildSidebarFooter(profileAsync),
        ],
      ),
    );
  }

  Widget _buildSidebarHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => setState(() => _sidebarCollapsed = !_sidebarCollapsed),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: AppTheme.goldGradient,
                borderRadius: BorderRadius.circular(10),
                boxShadow: AppTheme.goldGlow,
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.black, size: 20),
            ),
          ),
          if (!_sidebarCollapsed) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'ElitesCircle',
                style: GoogleFonts.outfit(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textLight,
                  letterSpacing: 0.2,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_left, color: AppTheme.textMuted, size: 20),
              onPressed: () => setState(() => _sidebarCollapsed = !_sidebarCollapsed),
              tooltip: 'Collapse sidebar',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSidebarItem(_NavItem item) {
    final active = _isActive(item.path);

    return Tooltip(
      message: _sidebarCollapsed ? item.label : '',
      preferBelow: false,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: active ? AppTheme.goldGlowGradient : null,
          color: active ? AppTheme.primaryGold.withOpacity(0.12) : Colors.transparent,
          border: active
              ? Border.all(color: AppTheme.primaryGold.withOpacity(0.3), width: 1)
              : null,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.go(item.path),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: _sidebarCollapsed ? 0 : 14,
              vertical: 13,
            ),
            child: Row(
              mainAxisAlignment: _sidebarCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Icon(
                  active ? item.activeIcon : item.icon,
                  size: 22,
                  color: active ? AppTheme.primaryGold : AppTheme.textMuted,
                ),
                if (!_sidebarCollapsed) ...[
                  const SizedBox(width: 12),
                  Text(
                    item.label,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: active ? FontWeight.bold : FontWeight.w500,
                      color: active ? AppTheme.textLight : AppTheme.textMuted,
                    ),
                  ),
                  if (active) ...[
                    const Spacer(),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryGold,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarFooter(AsyncValue<dynamic> profileAsync) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: profileAsync.when(
        data: (profile) {
          if (profile == null) {
            return _buildSidebarLoginBtn();
          }
          return _buildSidebarProfile(profile);
        },
        loading: () => const SizedBox(height: 56),
        error: (_, __) => _buildSidebarLoginBtn(),
      ),
    );
  }

  Widget _buildSidebarLoginBtn() {
    if (_sidebarCollapsed) {
      return IconButton(
        icon: const Icon(Icons.login, color: AppTheme.primaryGold),
        onPressed: () => context.go('/login'),
        tooltip: 'Sign In',
      );
    }
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryGold,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: () => context.go('/login'),
        icon: const Icon(Icons.login, size: 16),
        label: Text(
          'Sign In / Sign Up',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
    );
  }

  Widget _buildSidebarProfile(dynamic profile) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.go('/profile'),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          mainAxisAlignment: _sidebarCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                gradient: AppTheme.goldGradient,
                shape: BoxShape.circle,
              ),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: AppTheme.cardNavy,
                child: Text(
                  (profile.fullName as String).isNotEmpty
                      ? (profile.fullName as String)[0].toUpperCase()
                      : 'U',
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGold,
                  ),
                ),
              ),
            ),
            if (!_sidebarCollapsed) ...[
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      profile.fullName as String,
                      style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textLight),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'View Profile',
                      style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout, size: 18, color: AppTheme.textMuted),
                onPressed: () async {
                  await ref.read(authRepositoryProvider).signOut();
                  if (mounted) context.go('/login');
                },
                tooltip: 'Sign Out',
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ─── Mobile Layout ────────────────────────────────────────────────────
  Widget _buildMobile() {
    int currentIndex = 0;
    for (int i = 0; i < _bottomNavItems.length; i++) {
      if (_isActive(_bottomNavItems[i].path)) {
        currentIndex = i;
        break;
      }
    }

    return Scaffold(
      backgroundColor: AppTheme.deepNavy,
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceNavy,
          border: const Border(top: BorderSide(color: AppTheme.glassBorder, width: 1)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, -4)),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_bottomNavItems.length, (i) {
                final item = _bottomNavItems[i];
                final isActive = _isActive(item.path);
                return Expanded(
                  child: InkWell(
                    onTap: () => context.go(item.path),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: EdgeInsets.all(isActive ? 8 : 0),
                            decoration: BoxDecoration(
                              color: isActive ? AppTheme.primaryGold.withOpacity(0.15) : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              isActive ? item.activeIcon : item.icon,
                              size: 22,
                              color: isActive ? AppTheme.primaryGold : AppTheme.textMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            style: GoogleFonts.outfit(
                              fontSize: 10,
                              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                              color: isActive ? AppTheme.primaryGold : AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String label, path;
  final IconData icon, activeIcon;
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.path,
  });
}
