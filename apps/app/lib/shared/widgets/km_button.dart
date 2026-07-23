import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';

enum KMButtonVariant { primary, secondary, ghost, danger }

enum KMButtonSize { small, medium, large }

/// Reusable button widget matching the KingdomMentor design system.
class KMButton extends StatelessWidget {
  const KMButton({
    required this.label,
    required this.onPressed,
    this.variant = KMButtonVariant.primary,
    this.size = KMButtonSize.medium,
    this.isLoading = false,
    this.icon,
    this.iconRight = false,
    this.fullWidth = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final KMButtonVariant variant;
  final KMButtonSize size;
  final bool isLoading;
  final IconData? icon;
  final bool iconRight;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Size specs
    final double height;
    final double paddingHorizontal;
    final double fontSize;
    final double iconSize;

    switch (size) {
      case KMButtonSize.small:
        height = 36;
        paddingHorizontal = AppSpacing.sm;
        fontSize = 13;
        iconSize = 16;
      case KMButtonSize.medium:
        height = AppTheme.minTapTarget; // 44px minimum tap target
        paddingHorizontal = AppSpacing.md;
        fontSize = 14;
        iconSize = 18;
      case KMButtonSize.large:
        height = 52;
        paddingHorizontal = AppSpacing.lg;
        fontSize = 16;
        iconSize = 20;
    }

    // Color & Style specs
    final Color bgColor;
    final Color fgColor;
    final BorderSide borderSide;

    switch (variant) {
      case KMButtonVariant.primary:
        bgColor = theme.colorScheme.primary;
        fgColor = theme.colorScheme.onPrimary;
        borderSide = BorderSide.none;
      case KMButtonVariant.secondary:
        bgColor = theme.colorScheme.secondaryContainer;
        fgColor = theme.colorScheme.onSecondaryContainer;
        borderSide = BorderSide.none;
      case KMButtonVariant.ghost:
        bgColor = Colors.transparent;
        fgColor = theme.colorScheme.primary;
        borderSide = BorderSide(color: theme.colorScheme.outline);
      case KMButtonVariant.danger:
        bgColor = theme.colorScheme.error;
        fgColor = theme.colorScheme.onError;
        borderSide = BorderSide.none;
    }

    final isInteractive = onPressed != null && !isLoading;

    final childContent = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fgColor),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ] else if (icon != null && !iconRight) ...[
          Icon(icon, size: iconSize, color: fgColor),
          const SizedBox(width: AppSpacing.sm),
        ],
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: isInteractive
                ? fgColor
                : fgColor.withValues(alpha: 0.5),
          ),
        ),
        if (icon != null && iconRight && !isLoading) ...[
          const SizedBox(width: AppSpacing.sm),
          Icon(icon, size: iconSize, color: fgColor),
        ],
      ],
    );

    final buttonStyle = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(fullWidth ? double.infinity : AppTheme.minTapTarget, height),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: paddingHorizontal),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return bgColor.withValues(alpha: 0.4);
        }
        return bgColor;
      }),
      foregroundColor: WidgetStatePropertyAll(fgColor),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
          side: borderSide,
        ),
      ),
      elevation: const WidgetStatePropertyAll(0),
    );

    return SizedBox(
      height: height,
      width: fullWidth ? double.infinity : null,
      child: TextButton(
        onPressed: isInteractive ? onPressed : null,
        style: buttonStyle,
        child: childContent,
      ),
    );
  }
}
