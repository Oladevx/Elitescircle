import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';

enum ECButtonVariant { primary, secondary, ghost, outline, danger }

enum ECButtonSize { small, medium, large }

/// 2026 SaaS Tactile Button with press scale feedback, electric gradient, and crisp borders.
class ECButton extends StatefulWidget {
  const ECButton({
    required this.label,
    required this.onPressed,
    this.variant = ECButtonVariant.primary,
    this.size = ECButtonSize.medium,
    this.isLoading = false,
    this.icon,
    this.iconRight = false,
    this.fullWidth = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final ECButtonVariant variant;
  final ECButtonSize size;
  final bool isLoading;
  final IconData? icon;
  final bool iconRight;
  final bool fullWidth;

  @override
  State<ECButton> createState() => _ECButtonState();
}

class _ECButtonState extends State<ECButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Size specs
    final double height;
    final double paddingHorizontal;
    final double fontSize;
    final double iconSize;

    switch (widget.size) {
      case ECButtonSize.small:
        height = 36;
        paddingHorizontal = AppSpacing.sm + 4;
        fontSize = 13;
        iconSize = 15;
      case ECButtonSize.medium:
        height = AppTheme.minTapTarget; // 44px
        paddingHorizontal = AppSpacing.md;
        fontSize = 14;
        iconSize = 18;
      case ECButtonSize.large:
        height = 50;
        paddingHorizontal = AppSpacing.lg;
        fontSize = 15;
        iconSize = 20;
    }

    final isInteractive = widget.onPressed != null && !widget.isLoading;

    // Variant specs
    Decoration decoration;
    Color fgColor;

    switch (widget.variant) {
      case ECButtonVariant.primary:
        fgColor = Colors.white;
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          gradient: isInteractive
              ? const LinearGradient(
                  colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isInteractive ? null : theme.colorScheme.primary.withValues(alpha: 0.4),
          boxShadow: isInteractive
              ? [
                  BoxShadow(
                    color: const Color(0xFF6366F1).withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.15),
            width: 1,
          ),
        );
      case ECButtonVariant.secondary:
        fgColor = isDark ? Colors.white : AppTheme.onBackgroundLight;
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          color: isDark ? const Color(0xFF1C1D24) : const Color(0xFFE2E8F0),
          border: Border.all(
            color: isDark ? const Color(0x1FFFFFFF) : const Color(0x0F000000),
            width: 1,
          ),
        );
      case ECButtonVariant.outline:
        fgColor = theme.colorScheme.primary;
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          color: Colors.transparent,
          border: Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.6),
            width: 1.5,
          ),
        );
      case ECButtonVariant.ghost:
        fgColor = isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight;
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          color: Colors.transparent,
        );
      case ECButtonVariant.danger:
        fgColor = Colors.white;
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          color: theme.colorScheme.error,
          boxShadow: isInteractive
              ? [
                  BoxShadow(
                    color: theme.colorScheme.error.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        );
    }

    final childContent = Row(
      mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fgColor),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ] else if (widget.icon != null && !widget.iconRight) ...[
          Icon(widget.icon, size: iconSize, color: fgColor),
          const SizedBox(width: AppSpacing.sm),
        ],
        Text(
          widget.label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            color: isInteractive ? fgColor : fgColor.withValues(alpha: 0.5),
          ),
        ),
        if (widget.icon != null && widget.iconRight && !widget.isLoading) ...[
          const SizedBox(width: AppSpacing.sm),
          Icon(widget.icon, size: iconSize, color: fgColor),
        ],
      ],
    );

    return GestureDetector(
      onTapDown: isInteractive ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: isInteractive ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: isInteractive ? () => setState(() => _isPressed = false) : null,
      onTap: isInteractive ? widget.onPressed : null,
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: height,
          width: widget.fullWidth ? double.infinity : null,
          padding: EdgeInsets.symmetric(horizontal: paddingHorizontal),
          decoration: decoration,
          alignment: Alignment.center,
          child: childContent,
        ),
      ),
    );
  }
}
