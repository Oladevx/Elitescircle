import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';

enum ECBadgeVariant { primary, secondary, success, warning, error, outline }

/// Status badge or notification count indicator.
class ECBadge extends StatelessWidget {
  const ECBadge({
    required this.label,
    this.variant = ECBadgeVariant.primary,
    this.icon,
    super.key,
  });

  final String label;
  final ECBadgeVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color bg;
    Color fg;
    var border = BorderSide.none;

    switch (variant) {
      case ECBadgeVariant.primary:
        bg = theme.colorScheme.primaryContainer;
        fg = theme.colorScheme.onPrimaryContainer;
      case ECBadgeVariant.secondary:
        bg = theme.colorScheme.secondaryContainer;
        fg = theme.colorScheme.onSecondaryContainer;
      case ECBadgeVariant.success:
        bg = AppTheme.successLight.withValues(alpha: 0.15);
        fg = AppTheme.successLight;
      case ECBadgeVariant.warning:
        bg = AppTheme.warningLight.withValues(alpha: 0.15);
        fg = AppTheme.warningLight;
      case ECBadgeVariant.error:
        bg = theme.colorScheme.errorContainer;
        fg = theme.colorScheme.onErrorContainer;
      case ECBadgeVariant.outline:
        bg = Colors.transparent;
        fg = theme.colorScheme.onSurface;
        border = BorderSide(color: theme.colorScheme.outline);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: border != BorderSide.none ? Border.fromBorderSide(border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
