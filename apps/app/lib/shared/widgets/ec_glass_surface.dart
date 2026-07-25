import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';

/// Premium glass morphism surface primitive used by modals, panels, bottom sheets.
class ECGlassSurface extends StatelessWidget {
  const ECGlassSurface({
    required this.child,
    this.blur = 20,
    this.borderRadius,
    this.border = true,
    this.gradient = true,
    this.padding,
    this.margin,
    this.boxShadow,
    this.color,
    super.key,
  });

  final Widget child;
  final double blur;
  final BorderRadius? borderRadius;
  final bool border;
  final bool gradient;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final List<BoxShadow>? boxShadow;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(AppRadius.xl);

    final bgColor = color ??
        (isDark
            ? const Color(0xFF16112A).withValues(alpha: 0.8)
            : Colors.white.withValues(alpha: 0.85));

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: boxShadow ?? (isDark ? AppShadows.modalDark : AppShadows.modalLight),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: radius,
              color: bgColor,
              gradient: gradient
                  ? (isDark
                      ? LinearGradient(
                          colors: [
                            const Color(0xFF1E1835).withValues(alpha: 0.85),
                            const Color(0xFF16112A).withValues(alpha: 0.75),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : LinearGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.92),
                            const Color(0xFFF3F0FF).withValues(alpha: 0.80),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ))
                  : null,
              border: border
                  ? Border.all(
                      color: isDark
                          ? const Color(0x22FFFFFF)
                          : const Color(0x22000000),
                      width: 1,
                    )
                  : null,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
