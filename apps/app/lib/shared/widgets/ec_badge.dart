import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';

enum ECBadgeVariant { primary, secondary, success, warning, error, outline, live }

/// 2026 SaaS Status Badge & Notification Count Pill.
class ECBadge extends StatefulWidget {
  const ECBadge({
    required this.label,
    this.variant = ECBadgeVariant.primary,
    this.icon,
    this.isLive = false,
    this.useMonospace = false,
    super.key,
  });

  final String label;
  final ECBadgeVariant variant;
  final IconData? icon;
  final bool isLive;
  final bool useMonospace;

  @override
  State<ECBadge> createState() => _ECBadgeState();
}

class _ECBadgeState extends State<ECBadge> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (widget.isLive || widget.variant == ECBadgeVariant.live) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Color bg;
    Color fg;
    BorderSide border = BorderSide.none;

    switch (widget.variant) {
      case ECBadgeVariant.primary:
        bg = const Color(0xFF6366F1).withValues(alpha: 0.15);
        fg = isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5);
        border = BorderSide(color: fg.withValues(alpha: 0.3));
      case ECBadgeVariant.secondary:
        bg = isDark ? const Color(0xFF1E202E) : const Color(0xFFF1F5F9);
        fg = isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
      case ECBadgeVariant.success:
        bg = AppTheme.successDark.withValues(alpha: 0.15);
        fg = AppTheme.successDark;
        border = BorderSide(color: fg.withValues(alpha: 0.3));
      case ECBadgeVariant.warning:
        bg = AppTheme.warningDark.withValues(alpha: 0.15);
        fg = AppTheme.warningDark;
        border = BorderSide(color: fg.withValues(alpha: 0.3));
      case ECBadgeVariant.error:
        bg = theme.colorScheme.error.withValues(alpha: 0.15);
        fg = theme.colorScheme.error;
        border = BorderSide(color: fg.withValues(alpha: 0.3));
      case ECBadgeVariant.outline:
        bg = Colors.transparent;
        fg = isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight;
        border = BorderSide(color: isDark ? AppTheme.dividerDark : AppTheme.dividerLight);
      case ECBadgeVariant.live:
        bg = const Color(0xFF10B981).withValues(alpha: 0.15);
        fg = const Color(0xFF10B981);
        border = BorderSide(color: fg.withValues(alpha: 0.4));
    }

    final isGlowing = widget.isLive || widget.variant == ECBadgeVariant.live;

    final textStyle = widget.useMonospace
        ? GoogleFonts.jetBrainsMono(fontSize: 11, fontWeight: FontWeight.w600, color: fg)
        : TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg, letterSpacing: -0.1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: border != BorderSide.none ? Border.fromBorderSide(border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isGlowing) ...[
            FadeTransition(
              opacity: Tween<double>(begin: 0.4, end: 1.0).animate(_pulseController),
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: fg,
                  boxShadow: [
                    BoxShadow(color: fg.withValues(alpha: 0.6), blurRadius: 6),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 5),
          ] else if (widget.icon != null) ...[
            Icon(widget.icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(widget.label, style: textStyle),
        ],
      ),
    );
  }
}
