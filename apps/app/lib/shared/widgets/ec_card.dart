import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';
import 'package:elites_circle_app/shared/widgets/ec_button.dart';

/// Elevated 2026 SaaS Card Component (Stripe / Raycast Standard)
class ECCard extends StatelessWidget {
  const ECCard({
    required this.child,
    this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.action,
    this.trendLabel,
    this.trendPositive = true,
    this.isLoading = false,
    this.isEmpty = false,
    this.emptyMessage = 'No data available',
    this.emptyActionLabel,
    this.onEmptyAction,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.headerPadding,
    this.gradient,
    this.onTap,
    super.key,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Widget? action;
  final String? trendLabel;
  final bool trendPositive;
  final bool isLoading;
  final bool isEmpty;
  final String emptyMessage;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? headerPadding;
  final Gradient? gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasHeader =
        title != null || subtitle != null || action != null || icon != null;
    const emeraldColor = Color(0xFF10B981);

    final cardBorder = isDark ? AppTheme.dividerDark : AppTheme.dividerLight;

    final cardBg = isDark ? AppTheme.surfaceVariantDark : AppTheme.surfaceLight;

    Widget bodyContent;

    if (isLoading) {
      bodyContent = Padding(
        padding: padding,
        child: Column(
          children: [
            Container(
                height: 20,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: theme.colorScheme.outline.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4))),
            const SizedBox(height: 12),
            Container(
                height: 14,
                width: 180,
                decoration: BoxDecoration(
                    color: theme.colorScheme.outline.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4))),
          ],
        ),
      );
    } else if (isEmpty) {
      bodyContent = Padding(
        padding: padding,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inbox_rounded,
                  size: 40,
                  color: theme.colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.4)),
              const SizedBox(height: 12),
              Text(emptyMessage,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              if (emptyActionLabel != null && onEmptyAction != null) ...[
                const SizedBox(height: 16),
                ECButton(
                  label: emptyActionLabel!,
                  size: ECButtonSize.small,
                  onPressed: onEmptyAction,
                ),
              ],
            ],
          ),
        ),
      );
    } else {
      bodyContent = Padding(
        padding: padding,
        child: child,
      );
    }

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasHeader) ...[
          Padding(
            padding: headerPadding ?? padding,
            child: Row(
              children: [
                if (icon != null) ...[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (iconColor ?? theme.colorScheme.primary)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(icon,
                        size: 18,
                        color: iconColor ?? theme.colorScheme.primary),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                            if (trendLabel != null) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: (trendPositive
                                          ? emeraldColor
                                          : Colors.red)
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      trendPositive
                                          ? Icons.arrow_upward_rounded
                                          : Icons.arrow_downward_rounded,
                                      size: 12,
                                      color: trendPositive
                                          ? emeraldColor
                                          : Colors.red,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      trendLabel!,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: trendPositive
                                            ? emeraldColor
                                            : Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (action != null) action!,
              ],
            ),
          ),
          Divider(height: 1, color: cardBorder),
        ],
        bodyContent,
      ],
    );

    final containerDecoration = BoxDecoration(
      color: gradient == null ? cardBg : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: cardBorder, width: 1),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );

    if (onTap != null) {
      return Container(
        decoration: containerDecoration,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: content,
          ),
        ),
      );
    }

    return Container(
      decoration: containerDecoration,
      child: content,
    );
  }
}
