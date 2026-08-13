import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_badge.dart';

class CommandItem {
  const CommandItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
    this.badge,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
  final String? badge;
}

/// 2026 SaaS Global Command Palette (Raycast / Linear Inspired)
class ECCommandPalette extends StatefulWidget {
  const ECCommandPalette({super.key});

  static Future<void> show(BuildContext context) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Command Palette',
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: const Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 48),
            child: ECCommandPalette(),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic).value,
          child: Opacity(
            opacity: anim1.value,
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<ECCommandPalette> createState() => _ECCommandPaletteState();
}

class _ECCommandPaletteState extends State<ECCommandPalette> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  int _selectedIndex = 0;

  static const List<CommandItem> _allCommands = [
    CommandItem(
      title: 'Explore Mentorship Cohorts',
      subtitle: 'Browse active cohort-based and 1-on-1 programs',
      icon: Icons.school_rounded,
      route: '/programs',
      badge: 'Cohorts',
    ),
    CommandItem(
      title: 'Join Live Room / Class',
      subtitle: 'Interactive Jitsi video call room with mentor',
      icon: Icons.video_call_rounded,
      route: '/live',
      badge: 'LIVE NOW',
    ),
    CommandItem(
      title: 'Intercessory Prayer Room',
      subtitle: 'Post prayer requests and pray in agreement',
      icon: Icons.volunteer_activism_rounded,
      route: '/prayer-room',
      badge: 'Spiritual',
    ),
    CommandItem(
      title: 'Digital Bookstore & Resources',
      subtitle: 'Download workbooks, eBooks, and audio teachings',
      icon: Icons.shopping_bag_rounded,
      route: '/store',
      badge: 'Store',
    ),
    CommandItem(
      title: 'Upcoming Ministry Events',
      subtitle: 'Reserve ticket passes and virtual registrations',
      icon: Icons.confirmation_number_rounded,
      route: '/events',
      badge: 'Events',
    ),
    CommandItem(
      title: 'AI Disciple Assistant',
      subtitle: 'Ask questions and search sermon transcript vectors',
      icon: Icons.auto_awesome_rounded,
      route: '/ai-assistant',
      badge: 'AI Vector',
    ),
    CommandItem(
      title: 'My Enrolled Programs & Certificates',
      subtitle: 'View course progress and verify earned certificates',
      icon: Icons.workspace_premium_rounded,
      route: '/my-programs',
    ),
    CommandItem(
      title: 'Profile & Account Settings',
      subtitle: 'Manage user security, notifications, and bio',
      icon: Icons.person_outline_rounded,
      route: '/profile',
    ),
  ];

  List<CommandItem> _filteredCommands = _allCommands;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filteredCommands = _allCommands;
      } else {
        _filteredCommands = _allCommands.where((cmd) {
          return cmd.title.toLowerCase().contains(query) ||
              cmd.subtitle.toLowerCase().contains(query);
        }).toList();
      }
      _selectedIndex = 0;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _executeCommand(CommandItem item) {
    Navigator.of(context).pop();
    context.go(item.route);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bg = isDark ? const Color(0xFF0D0E12) : Colors.white;
    final border = isDark ? const Color(0xFF1E2028) : const Color(0xFFE2E8F0);

    return Container(
      constraints: const BoxConstraints(maxWidth: 620, maxHeight: 520),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.15),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Search Input Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  color: isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _focusNode,
                    autofocus: true,
                    style: GoogleFonts.manrope(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: isDark ? AppTheme.onBackgroundDark : AppTheme.onBackgroundLight,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Type a command or search feature...',
                      hintStyle: GoogleFonts.manrope(
                        fontSize: 16,
                        color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1C1D24) : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'ESC',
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
          Divider(height: 1, color: border),

          // Command List
          Flexible(
            child: _filteredCommands.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'No commands matching "${_searchController.text}"',
                        style: GoogleFonts.manrope(
                          color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    itemCount: _filteredCommands.length,
                    itemBuilder: (context, index) {
                      final item = _filteredCommands[index];
                      final isSelected = index == _selectedIndex;

                      return InkWell(
                        onTap: () => _executeCommand(item),
                        borderRadius: BorderRadius.circular(AppRadius.md - 2),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 100),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? (isDark ? const Color(0xFF1C1D24) : const Color(0xFFF1F5F9))
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.md - 2),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF14151B)
                                      : const Color(0xFFE2E8F0),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(item.icon, size: 18, color: const Color(0xFF6366F1)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: GoogleFonts.manrope(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? AppTheme.onBackgroundDark
                                            : AppTheme.onBackgroundLight,
                                      ),
                                    ),
                                    Text(
                                      item.subtitle,
                                      style: GoogleFonts.manrope(
                                        fontSize: 12,
                                        color: isDark
                                            ? const Color(0xFF64748B)
                                            : const Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (item.badge != null) ...[
                                const SizedBox(width: 8),
                                ECBadge(
                                  label: item.badge!,
                                  variant: item.badge == 'LIVE NOW'
                                      ? ECBadgeVariant.live
                                      : ECBadgeVariant.secondary,
                                  useMonospace: true,
                                ),
                              ],
                              const SizedBox(width: 8),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 16,
                                color: isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          Divider(height: 1, color: border),
          // Quick Footer Hints
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  'ElitesCircle Quick Command Engine',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    color: isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8),
                  ),
                ),
                const Spacer(),
                Text(
                  'Use ↑ ↓ to navigate, ↵ to select',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    color: isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
