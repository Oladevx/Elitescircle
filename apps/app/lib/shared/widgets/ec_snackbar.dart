import 'package:flutter/material.dart';
import 'package:elites_circle_app/core/theme/app_theme.dart';

enum ECSnackbarType { success, error, warning, info }

/// Snackbar utility for consistent toast notifications across the app.
abstract class ECSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    ECSnackbarType type = ECSnackbarType.info,
    Duration duration = const Duration(seconds: 4),
    SnackBarAction? action,
  }) {
    final theme = Theme.of(context);

    Color bg;
    Color fg;
    IconData icon;

    switch (type) {
      case ECSnackbarType.success:
        bg = AppTheme.successLight;
        fg = Colors.white;
        icon = Icons.check_circle_outline_rounded;
      case ECSnackbarType.error:
        bg = theme.colorScheme.error;
        fg = theme.colorScheme.onError;
        icon = Icons.error_outline_rounded;
      case ECSnackbarType.warning:
        bg = AppTheme.warningLight;
        fg = Colors.black;
        icon = Icons.warning_amber_rounded;
      case ECSnackbarType.info:
        bg = theme.colorScheme.primary;
        fg = theme.colorScheme.onPrimary;
        icon = Icons.info_outline_rounded;
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: bg,
        duration: duration,
        action: action,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        content: Row(
          children: [
            Icon(icon, color: fg, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: fg, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
