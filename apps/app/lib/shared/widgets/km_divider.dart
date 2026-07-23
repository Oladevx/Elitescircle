import 'package:flutter/material.dart';
import 'package:kingdom_mentor_app/core/theme/app_theme.dart';

/// Labeled divider (e.g. "or continue with") matching KingdomMentor design tokens.
class KMDivider extends StatelessWidget {
  const KMDivider({
    this.label,
    super.key,
  });

  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (label == null || label!.isEmpty) {
      return const Divider();
    }

    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            label!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}
