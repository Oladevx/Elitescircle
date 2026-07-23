import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// KingdomMentor design system — single source of truth for all visual tokens.
/// Loop 2 builds on this with full component primitives.
/// NO ad-hoc colors or spacing after this file exists.
abstract class AppTheme {
  // ── Color Palette ─────────────────────────────────────────
  // Primary: Deep Violet — wisdom, authority, ministerial weight
  static const Color primaryLight = Color(0xFF4A1D96);
  static const Color primaryDark = Color(0xFF7C3AED);
  static const Color primaryVariantLight = Color(0xFF6D28D9);
  static const Color primaryVariantDark = Color(0xFF8B5CF6);

  // Secondary: Amber Gold — warmth, the divine, hope
  static const Color secondaryLight = Color(0xFFD97706);
  static const Color secondaryDark = Color(0xFFF59E0B);

  // Backgrounds
  static const Color backgroundLight = Color(0xFFFAFAF9);
  static const Color backgroundDark = Color(0xFF0F0F11);

  // Surfaces
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1C1C1F);
  static const Color surfaceVariantLight = Color(0xFFF3F4F6);
  static const Color surfaceVariantDark = Color(0xFF2A2A2F);

  // Text on colors
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onBackgroundLight = Color(0xFF111827);
  static const Color onBackgroundDark = Color(0xFFF9FAFB);
  static const Color onSurfaceLight = Color(0xFF374151);
  static const Color onSurfaceDark = Color(0xFFE5E7EB);

  // Semantic
  static const Color errorLight = Color(0xFFDC2626);
  static const Color errorDark = Color(0xFFEF4444);
  static const Color successLight = Color(0xFF16A34A);
  static const Color successDark = Color(0xFF22C55E);
  static const Color warningLight = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFF59E0B);

  // Dividers
  static const Color dividerLight = Color(0xFFE5E7EB);
  static const Color dividerDark = Color(0xFF2D2D35);

  // ── Spacing ───────────────────────────────────────────────
  // Use AppSpacing constants — never raw doubles in widgets
  static const double spaceXS = 4.0;
  static const double spaceSM = 8.0;
  static const double spaceMD = 16.0;
  static const double spaceLG = 24.0;
  static const double spaceXL = 32.0;
  static const double spaceXXL = 48.0;
  static const double spaceXXXL = 64.0;

  // ── Border Radius ─────────────────────────────────────────
  static const double radiusSM = 6.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusFull = 999.0;

  // ── Breakpoints ───────────────────────────────────────────
  static const double breakpointMobile = 480.0;
  static const double breakpointTablet = 768.0;
  static const double breakpointDesktop = 1024.0;

  // ── Minimum tap target ────────────────────────────────────
  static const double minTapTarget = 44.0;

  // ── Light Theme ───────────────────────────────────────────
  static ThemeData get light => _buildTheme(brightness: Brightness.light);

  // ── Dark Theme ────────────────────────────────────────────
  static ThemeData get dark => _buildTheme(brightness: Brightness.dark);

  static ThemeData _buildTheme({required Brightness brightness}) {
    final isLight = brightness == Brightness.light;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: isLight ? primaryLight : primaryDark,
      onPrimary: onPrimary,
      primaryContainer: isLight ? primaryVariantLight : primaryVariantDark,
      onPrimaryContainer: onPrimary,
      secondary: isLight ? secondaryLight : secondaryDark,
      onSecondary: onPrimary,
      secondaryContainer: isLight ? const Color(0xFFFEF3C7) : const Color(0xFF78350F),
      onSecondaryContainer: isLight ? const Color(0xFF78350F) : const Color(0xFFFEF3C7),
      surface: isLight ? surfaceLight : surfaceDark,
      onSurface: isLight ? onSurfaceLight : onSurfaceDark,
      surfaceContainerHighest: isLight ? surfaceVariantLight : surfaceVariantDark,
      onSurfaceVariant: isLight ? onSurfaceLight : onSurfaceDark,
      error: isLight ? errorLight : errorDark,
      onError: onPrimary,
      outline: isLight ? dividerLight : dividerDark,
      outlineVariant: isLight ? const Color(0xFFD1D5DB) : const Color(0xFF3F3F47),
      shadow: Colors.black.withOpacity(0.1),
      scrim: Colors.black.withOpacity(0.5),
      inverseSurface: isLight ? surfaceDark : surfaceLight,
      onInverseSurface: isLight ? onBackgroundDark : onBackgroundLight,
      inversePrimary: isLight ? primaryDark : primaryLight,
    );

    // Typography — Playfair Display for display/headlines, Inter for body
    final textTheme = TextTheme(
      displayLarge: GoogleFonts.playfairDisplay(
        fontSize: 48, fontWeight: FontWeight.w700,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      displayMedium: GoogleFonts.playfairDisplay(
        fontSize: 36, fontWeight: FontWeight.w600,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      displaySmall: GoogleFonts.playfairDisplay(
        fontSize: 30, fontWeight: FontWeight.w600,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      headlineLarge: GoogleFonts.inter(
        fontSize: 28, fontWeight: FontWeight.w700,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      headlineMedium: GoogleFonts.inter(
        fontSize: 22, fontWeight: FontWeight.w600,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      headlineSmall: GoogleFonts.inter(
        fontSize: 18, fontWeight: FontWeight.w600,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 18, fontWeight: FontWeight.w600,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16, fontWeight: FontWeight.w500,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 14, fontWeight: FontWeight.w500,
        color: isLight ? onSurfaceLight : onSurfaceDark,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16, fontWeight: FontWeight.w400,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14, fontWeight: FontWeight.w400,
        color: isLight ? onSurfaceLight : onSurfaceDark,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12, fontWeight: FontWeight.w400,
        color: isLight ? onSurfaceLight : onSurfaceDark,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14, fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 12, fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: isLight ? onSurfaceLight : onSurfaceDark,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11, fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: isLight ? onSurfaceLight : onSurfaceDark,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: isLight ? backgroundLight : backgroundDark,
      dividerColor: isLight ? dividerLight : dividerDark,

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: isLight ? surfaceLight : surfaceDark,
        foregroundColor: isLight ? onBackgroundLight : onBackgroundDark,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: isLight ? onBackgroundLight : onBackgroundDark,
        ),
      ),

      // Cards
      cardTheme: CardThemeData(
        color: isLight ? surfaceLight : surfaceDark,
        elevation: isLight ? 1 : 0,
        shadowColor: Colors.black.withOpacity(0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          side: isLight
              ? BorderSide.none
              : BorderSide(color: dividerDark, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      // Input decoration
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? surfaceVariantLight : surfaceVariantDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          borderSide: BorderSide(
            color: isLight ? dividerLight : dividerDark,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          borderSide: BorderSide(
            color: isLight ? dividerLight : dividerDark,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          borderSide: BorderSide(
            color: isLight ? primaryLight : primaryDark,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          borderSide: BorderSide(
            color: isLight ? errorLight : errorDark,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          borderSide: BorderSide(
            color: isLight ? errorLight : errorDark,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: spaceMD,
          vertical: spaceMD,
        ),
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          color: isLight ? onSurfaceLight : onSurfaceDark,
        ),
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: (isLight ? onSurfaceLight : onSurfaceDark).withOpacity(0.5),
        ),
      ),

      // Elevated Button
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isLight ? primaryLight : primaryDark,
          foregroundColor: onPrimary,
          disabledBackgroundColor:
              (isLight ? primaryLight : primaryDark).withOpacity(0.4),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: spaceLG, vertical: spaceMD),
          minimumSize: const Size(minTapTarget, minTapTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMD),
          ),
          textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      // Outlined Button
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isLight ? primaryLight : primaryDark,
          side: BorderSide(
            color: isLight ? primaryLight : primaryDark,
            width: 1.5,
          ),
          padding: const EdgeInsets.symmetric(horizontal: spaceLG, vertical: spaceMD),
          minimumSize: const Size(minTapTarget, minTapTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMD),
          ),
          textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      // Text Button
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isLight ? primaryLight : primaryDark,
          padding: const EdgeInsets.symmetric(horizontal: spaceMD, vertical: spaceSM),
          minimumSize: const Size(minTapTarget, minTapTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMD),
          ),
          textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),

      // Bottom Navigation Bar
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isLight ? surfaceLight : surfaceDark,
        indicatorColor: (isLight ? primaryLight : primaryDark).withOpacity(0.12),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
              color: isLight ? primaryLight : primaryDark,
              size: 24,
            );
          }
          return IconThemeData(
            color: isLight ? onSurfaceLight : onSurfaceDark,
            size: 24,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isLight ? primaryLight : primaryDark,
            );
          }
          return GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: isLight ? onSurfaceLight : onSurfaceDark,
          );
        }),
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.08),
      ),

      // Navigation Rail (web/desktop)
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isLight ? surfaceLight : surfaceDark,
        selectedIconTheme: IconThemeData(
          color: isLight ? primaryLight : primaryDark,
          size: 24,
        ),
        unselectedIconTheme: IconThemeData(
          color: isLight ? onSurfaceLight : onSurfaceDark,
          size: 24,
        ),
        selectedLabelTextStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isLight ? primaryLight : primaryDark,
        ),
        unselectedLabelTextStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: isLight ? onSurfaceLight : onSurfaceDark,
        ),
        indicatorColor: (isLight ? primaryLight : primaryDark).withOpacity(0.12),
        elevation: 0,
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: isLight ? dividerLight : dividerDark,
        thickness: 1,
        space: 1,
      ),

      // Snackbar
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMD)),
        contentTextStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400),
      ),

      // Chip
      chipTheme: ChipThemeData(
        backgroundColor: isLight ? surfaceVariantLight : surfaceVariantDark,
        selectedColor: (isLight ? primaryLight : primaryDark).withOpacity(0.15),
        labelStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
        padding: const EdgeInsets.symmetric(horizontal: spaceSM, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusFull)),
        side: BorderSide(color: isLight ? dividerLight : dividerDark, width: 1),
      ),
    );
  }
}

/// Convenience class for consistent spacing usage
abstract class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;
}

/// Convenience class for responsive breakpoints
abstract class AppBreakpoints {
  static const double mobile = 480.0;
  static const double tablet = 768.0;
  static const double desktop = 1024.0;

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < tablet;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobile && width < desktop;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= desktop;
}
