import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ElitesCircle design system — single source of truth for all visual tokens.
/// NO ad-hoc colors or spacing anywhere in the app after this file exists.
abstract class AppTheme {
  // ── 2026 SaaS Color Palette (Linear / Stripe / Raycast Benchmarks) ──────
  static const Color primaryLight = Color(0xFF4F46E5); // Indigo 600
  static const Color primaryDark = Color(0xFF6366F1); // Indigo 500
  static const Color primaryVariantLight = Color(0xFF4338CA);
  static const Color primaryVariantDark = Color(0xFF818CF8);
  static const Color secondaryLight = Color(0xFFD97706); // Amber 600
  static const Color secondaryDark = Color(0xFFF59E0B); // Amber 500
  static const Color backgroundLight = Color(0xFFF8FAFC); // Slate 50
  static const Color backgroundDark = Color(0xFF08090A); // Obsidian Deep Base
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF0D0E12); // Obsidian Surface
  static const Color surfaceVariantLight = Color(0xFFF1F5F9);
  static const Color surfaceVariantDark = Color(0xFF14151B); // Obsidian Elevated
  static const Color surfaceElevatedDark = Color(0xFF1C1D24); // Obsidian Popover/Modal
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onBackgroundLight = Color(0xFF0F172A); // Slate 900
  static const Color onBackgroundDark = Color(0xFFF8FAFC); // Slate 50
  static const Color onSurfaceLight = Color(0xFF334155); // Slate 700
  static const Color onSurfaceDark = Color(0xFFCBD5E1); // Slate 300
  static const Color errorLight = Color(0xFFE11D48); // Rose 600
  static const Color errorDark = Color(0xFFF43F5E); // Rose 500
  static const Color successLight = Color(0xFF059669); // Emerald 600
  static const Color successDark = Color(0xFF10B981); // Emerald 500
  static const Color warningLight = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFF59E0B);
  static const Color dividerLight = Color(0xFFE2E8F0);
  static const Color dividerDark = Color(0xFF1E2028); // Hairline dark border

  // Glass & Ambient Effects
  static const Color glassBorderLight = Color(0x1F000000); // 12% black
  static const Color glassBorderDark = Color(0x1FFFFFFF);  // 12% white translucent

  // ── Spacing ───────────────────────────────────────────────
  static const double spaceXS = 4;
  static const double spaceSM = 8;
  static const double spaceMD = 16;
  static const double spaceLG = 24;
  static const double spaceXL = 32;
  static const double spaceXXL = 48;
  static const double spaceXXXL = 64;

  // ── Border Radius ─────────────────────────────────────────
  static const double radiusSM = 8;
  static const double radiusMD = 14;
  static const double radiusLG = 18;
  static const double radiusXL = 24;
  static const double radiusFull = 999;

  // ── Breakpoints ───────────────────────────────────────────
  static const double breakpointMobile = 480;
  static const double breakpointTablet = 768;
  static const double breakpointDesktop = 1024;

  // ── Minimum tap target (WCAG) ─────────────────────────────
  static const double minTapTarget = 44;

  // ── Themes ────────────────────────────────────────────────
  static ThemeData get light => _buildTheme(brightness: Brightness.light);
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
      shadow: Colors.black.withValues(alpha: 0.1),
      scrim: Colors.black.withValues(alpha: 0.5),
      inverseSurface: isLight ? surfaceDark : surfaceLight,
      onInverseSurface: isLight ? onBackgroundDark : onBackgroundLight,
      inversePrimary: isLight ? primaryDark : primaryLight,
    );

    final textTheme = TextTheme(
      displayLarge: GoogleFonts.plusJakartaSans(
        fontSize: 48, fontWeight: FontWeight.w800, letterSpacing: -1.2, height: 1.1,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      displayMedium: GoogleFonts.plusJakartaSans(
        fontSize: 36, fontWeight: FontWeight.w700, letterSpacing: -0.9, height: 1.15,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      displaySmall: GoogleFonts.plusJakartaSans(
        fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.7, height: 1.2,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      headlineLarge: GoogleFonts.plusJakartaSans(
        fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.5, height: 1.25,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      headlineMedium: GoogleFonts.plusJakartaSans(
        fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.4, height: 1.3,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      headlineSmall: GoogleFonts.plusJakartaSans(
        fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: -0.3, height: 1.35,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      titleLarge: GoogleFonts.plusJakartaSans(
        fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.2, height: 1.35,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -0.1, height: 1.4,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      titleSmall: GoogleFonts.plusJakartaSans(
        fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.0, height: 1.4,
        color: isLight ? onSurfaceLight : onSurfaceDark,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.5,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.0, height: 1.5,
        color: isLight ? const Color(0xFF475569) : const Color(0xFF94A3B8),
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.1, height: 1.45,
        color: isLight ? const Color(0xFF64748B) : const Color(0xFF64748B),
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.2, height: 1.2,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.4, height: 1.2,
        color: isLight ? onSurfaceLight : onSurfaceDark,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8, height: 1.2,
        color: isLight ? onSurfaceLight : onSurfaceDark,
      ),
    );

    final primary = isLight ? primaryLight : primaryDark;
    final onSurface = isLight ? onSurfaceLight : onSurfaceDark;
    final surface = isLight ? surfaceLight : surfaceDark;
    final surfaceVariant = isLight ? surfaceVariantLight : surfaceVariantDark;
    final divider = isLight ? dividerLight : dividerDark;
    final error = isLight ? errorLight : errorDark;
    final onBg = isLight ? onBackgroundLight : onBackgroundDark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: isLight ? backgroundLight : backgroundDark,
      dividerColor: divider,

      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: onBg,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18, fontWeight: FontWeight.w600, color: onBg,
        ),
      ),

      cardTheme: CardThemeData(
        color: surface,
        elevation: isLight ? 1 : 0,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          side: isLight ? BorderSide.none : BorderSide(color: divider),
        ),
        margin: EdgeInsets.zero,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          borderSide: BorderSide(color: divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          borderSide: BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          borderSide: BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMD),
          borderSide: BorderSide(color: error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: spaceMD, vertical: spaceMD,
        ),
        labelStyle: GoogleFonts.inter(fontSize: 14, color: onSurface),
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: onSurface.withValues(alpha: 0.5),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          disabledBackgroundColor: primary.withValues(alpha: 0.4),
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: spaceLG, vertical: spaceMD,
          ),
          minimumSize: const Size(minTapTarget, minTapTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMD),
          ),
          textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary, width: 1.5),
          padding: const EdgeInsets.symmetric(
            horizontal: spaceLG, vertical: spaceMD,
          ),
          minimumSize: const Size(minTapTarget, minTapTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMD),
          ),
          textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          padding: const EdgeInsets.symmetric(
            horizontal: spaceMD, vertical: spaceSM,
          ),
          minimumSize: const Size(minTapTarget, minTapTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMD),
          ),
          textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withValues(alpha: 0.12),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: primary, size: 24);
          }
          return IconThemeData(color: onSurface, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.inter(
              fontSize: 12, fontWeight: FontWeight.w600, color: primary,
            );
          }
          return GoogleFonts.inter(
            fontSize: 12, fontWeight: FontWeight.w400, color: onSurface,
          );
        }),
        elevation: 3,
        shadowColor: Colors.black.withValues(alpha: 0.08),
      ),

      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        selectedIconTheme: IconThemeData(color: primary, size: 24),
        unselectedIconTheme: IconThemeData(color: onSurface, size: 24),
        selectedLabelTextStyle: GoogleFonts.inter(
          fontSize: 12, fontWeight: FontWeight.w600, color: primary,
        ),
        unselectedLabelTextStyle: GoogleFonts.inter(
          fontSize: 12, fontWeight: FontWeight.w400, color: onSurface,
        ),
        indicatorColor: primary.withValues(alpha: 0.12),
      ),

      dividerTheme: DividerThemeData(color: divider, thickness: 1, space: 1),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMD),
        ),
        contentTextStyle: GoogleFonts.inter(fontSize: 14),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: surfaceVariant,
        selectedColor: primary.withValues(alpha: 0.15),
        labelStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
        padding: const EdgeInsets.symmetric(horizontal: spaceSM, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusFull),
        ),
        side: BorderSide(color: divider),
      ),
    );
  }
}

/// Consistent spacing constants — use these everywhere, never raw doubles.
abstract class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;
}

/// Responsive breakpoint helpers.
abstract class AppBreakpoints {
  static const double mobile = 480;
  static const double tablet = 768;
  static const double desktop = 1024;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < tablet;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= mobile && width < desktop;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktop;
}

/// Border radius tokens.
abstract class AppRadius {
  static const double sm = 6;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 999;
}
