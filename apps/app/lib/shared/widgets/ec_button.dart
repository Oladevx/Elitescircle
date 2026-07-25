import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';

enum ECButtonVariant { primary, secondary, ghost, outline, danger, gold }
enum ECButtonSize { small, medium, large }

/// Premium 2026 tactile button — spring physics, haptic feedback, gradient.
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

class _ECButtonState extends State<ECButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.965).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(_) {
    if (widget.onPressed == null || widget.isLoading) return;
    _controller.forward();
    HapticFeedback.lightImpact();
  }

  void _onTapUp(_) => _controller.reverse();
  void _onTapCancel() => _controller.reverse();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isInteractive = widget.onPressed != null && !widget.isLoading;

    // ── Size specs ───────────────────────────────────────────────────────────
    final double height;
    final double hPad;
    final double fontSize;
    final double iconSize;
    final double borderRadius;

    switch (widget.size) {
      case ECButtonSize.small:
        height = 34;
        hPad = AppSpacing.sm + 4;
        fontSize = 12;
        iconSize = 14;
        borderRadius = AppRadius.sm + 2;
      case ECButtonSize.medium:
        height = AppTheme.minTapTarget;
        hPad = AppSpacing.md;
        fontSize = 14;
        iconSize = 16;
        borderRadius = AppRadius.md;
      case ECButtonSize.large:
        height = 52;
        hPad = AppSpacing.lg;
        fontSize = 15;
        iconSize = 18;
        borderRadius = AppRadius.lg;
    }

    // ── Variant specs ────────────────────────────────────────────────────────
    Decoration decoration;
    Color fgColor;
    List<BoxShadow> shadows;

    switch (widget.variant) {
      case ECButtonVariant.primary:
        fgColor = Colors.white;
        shadows = isInteractive ? AppShadows.purpleGlow() : [];
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: isInteractive ? AppGradients.electricPurple : null,
          color: isInteractive ? null : (isDark ? const Color(0xFF3D2B6B) : const Color(0xFFB39DDB)),
        );

      case ECButtonVariant.gold:
        fgColor = Colors.white;
        shadows = isInteractive ? AppShadows.goldGlow() : [];
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: isInteractive ? AppGradients.kingdomGold : null,
          color: isInteractive ? null : (isDark ? const Color(0xFF6B4100) : const Color(0xFFD4A76A)),
        );

      case ECButtonVariant.secondary:
        fgColor = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
        shadows = [];
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          color: isDark
              ? const Color(0xFF1F1840).withValues(alpha: 0.8)
              : const Color(0xFFEDE9FE),
        );

      case ECButtonVariant.ghost:
        fgColor = isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight;
        shadows = [];
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          color: Colors.transparent,
        );

      case ECButtonVariant.outline:
        fgColor = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
        shadows = [];
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          color: Colors.transparent,
          border: Border.all(
            color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
            width: 1.5,
          ),
        );

      case ECButtonVariant.danger:
        fgColor = Colors.white;
        shadows = isInteractive
            ? [
                BoxShadow(
                  color: const Color(0xFFDC2626).withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                  spreadRadius: -4,
                )
              ]
            : [];
        decoration = BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: isInteractive
              ? const LinearGradient(
                  colors: [Color(0xFFF87171), Color(0xFFDC2626)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isInteractive ? null : const Color(0xFF9B1C1C),
        );
    }

    // ── Layout ───────────────────────────────────────────────────────────────
    Widget content;
    if (widget.isLoading) {
      content = SizedBox(
        width: iconSize,
        height: iconSize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: fgColor,
        ),
      );
    } else {
      final label = Text(
        widget.label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: fgColor,
          letterSpacing: 0.1,
          height: 1,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );

      if (widget.icon != null) {
        final icon = Icon(widget.icon, size: iconSize, color: fgColor);
        content = Row(
          mainAxisSize: MainAxisSize.min,
          children: widget.iconRight
              ? [label, const SizedBox(width: 6), icon]
              : [icon, const SizedBox(width: 6), label],
        );
      } else {
        content = label;
      }
    }

    return Semantics(
      label: widget.label,
      button: true,
      enabled: isInteractive,
      child: ScaleTransition(
        scale: _scale,
        child: GestureDetector(
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          onTap: isInteractive ? widget.onPressed : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: height,
            width: widget.fullWidth ? double.infinity : null,
            padding: EdgeInsets.symmetric(horizontal: hPad),
            decoration: decoration,
            constraints: BoxConstraints(minWidth: height),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                boxShadow: shadows,
              ),
              child: Center(child: content),
            ),
          ),
        ),
      ),
    );
  }
}

/// Standalone icon button with spring press feedback
class ECIconButton extends StatefulWidget {
  const ECIconButton({
    required this.icon,
    required this.onPressed,
    this.size = 40,
    this.tooltip,
    this.color,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final String? tooltip;
  final Color? color;

  @override
  State<ECIconButton> createState() => _ECIconButtonState();
}

class _ECIconButtonState extends State<ECIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1.0, end: 0.88)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = widget.color ??
        (isDark ? AppTheme.onSurfaceDark : AppTheme.onSurfaceLight);

    Widget btn = ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTapDown: (_) {
          if (widget.onPressed == null) return;
          _ctrl.forward();
          HapticFeedback.selectionClick();
        },
        onTapUp: (_) => _ctrl.reverse(),
        onTapCancel: () => _ctrl.reverse(),
        onTap: widget.onPressed,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Center(
            child: Icon(widget.icon, size: widget.size * 0.525, color: color),
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      btn = Tooltip(message: widget.tooltip!, child: btn);
    }
    return btn;
  }
}
