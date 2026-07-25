import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ElitesCircle 2026 Design System — Single Source of Truth
// Palette: Royal Purple (#7C3AED) + Kingdom Gold (#B45309)
// Benchmarks: Linear, Stripe, Raycast, Apple HIG, Revolut
// ─────────────────────────────────────────────────────────────────────────────

/// Spacing scale — 4pt grid system
class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;
}

/// Border radius scale
class AppRadius {
  AppRadius._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;
  static const double full = 999;
}

/// Responsive breakpoints
class AppBreakpoints {
  AppBreakpoints._();
  static const double mobile = 480;
  static const double tablet = 768;
  static const double desktop = 1024;
  static const double wide = 1280;

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < tablet;
  static bool isTablet(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return w >= tablet && w < desktop;
  }
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= desktop;
}

/// Named gradient definitions
class AppGradients {
  AppGradients._();

  /// Electric purple — primary CTA gradient
  static const LinearGradient electricPurple = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Royal purple — deeper variant
  static const LinearGradient royalPurple = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Kingdom gold — secondary CTA gradient
  static const LinearGradient kingdomGold = LinearGradient(
    colors: [Color(0xFFD97706), Color(0xFFB45309)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Aurora — hero/login background
  static const LinearGradient aurora = LinearGradient(
    colors: [Color(0xFF0D0515), Color(0xFF1A0A2E), Color(0xFF0D1117)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.5, 1.0],
  );

  /// Glass border — used on glass surfaces
  static const LinearGradient glassBorder = LinearGradient(
    colors: [Color(0x33FFFFFF), Color(0x08FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gold shimmer — premium badge/certificate gradient
  static const LinearGradient goldShimmer = LinearGradient(
    colors: [Color(0xFFB45309), Color(0xFFD97706), Color(0xFFF59E0B), Color(0xFFB45309)],
    stops: [0.0, 0.35, 0.65, 1.0],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  /// Subtle surface — used on dashboard cards in light mode
  static const LinearGradient subtleSurface = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF5F3FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Dark glass — dark mode card surface
  static const LinearGradient darkGlass = LinearGradient(
    colors: [Color(0xFF1A1625), Color(0xFF120E1E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Shadow definitions
class AppShadows {
  AppShadows._();

  static List<BoxShadow> get none => [];

  static List<BoxShadow> get cardLight => [
        BoxShadow(
          color: const Color(0x08000000),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
        BoxShadow(
          color: const Color(0x05000000),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get cardDark => [
        BoxShadow(
          color: const Color(0x40000000),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get modalLight => [
        BoxShadow(
          color: const Color(0x14000000),
          blurRadius: 40,
          offset: const Offset(0, 20),
        ),
      ];

  static List<BoxShadow> get modalDark => [
        BoxShadow(
          color: const Color(0x60000000),
          blurRadius: 40,
          offset: const Offset(0, 20),
        ),
      ];

  static List<BoxShadow> purpleGlow({double opacity = 0.3}) => [
        BoxShadow(
          color: const Color(0xFF7C3AED).withValues(alpha: opacity),
          blurRadius: 20,
          offset: const Offset(0, 4),
          spreadRadius: -4,
        ),
      ];

  static List<BoxShadow> goldGlow({double opacity = 0.25}) => [
        BoxShadow(
          color: const Color(0xFFB45309).withValues(alpha: opacity),
          blurRadius: 20,
          offset: const Offset(0, 4),
          spreadRadius: -4,
        ),
      ];
}

/// Primary design system class
abstract class AppTheme {
  // ── Royal Purple + Kingdom Gold Palette ─────────────────────────────────
  // Primary — Royal Purple
  static const Color primaryLight = Color(0xFF7C3AED);
  static const Color primaryDark = Color(0xFF8B5CF6);
  static const Color primaryVariantLight = Color(0xFF5B21B6);
  static const Color primaryVariantDark = Color(0xFFA78BFA);

  // Secondary — Kingdom Gold
  static const Color secondaryLight = Color(0xFFB45309);
  static const Color secondaryDark = Color(0xFFD97706);

  // Backgrounds — True Obsidian Dark, not grey
  static const Color backgroundLight = Color(0xFFF9F7FF); // Soft purple-tinted white
  static const Color backgroundDark = Color(0xFF07060D);  // True obsidian
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF0E0B18);     // Deep obsidian surface
  static const Color surfaceVariantLight = Color(0xFFF3F0FF); // Purple-tinted light
  static const Color surfaceVariantDark = Color(0xFF16112A);  // Obsidian elevated
  static const Color surfaceElevatedDark = Color(0xFF1E1835); // Obsidian popover/modal

  // Text
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onBackgroundLight = Color(0xFF1A0D3D);  // Deep purple-black
  static const Color onBackgroundDark = Color(0xFFF5F3FF);   // Purple-tinted white
  static const Color onSurfaceLight = Color(0xFF4C3A7A);     // Muted purple
  static const Color onSurfaceDark = Color(0xFFBFB4E0);      // Muted purple-white

  // Semantic
  static const Color errorLight = Color(0xFFDC2626);
  static const Color errorDark = Color(0xFFF87171);
  static const Color successLight = Color(0xFF059669);
  static const Color successDark = Color(0xFF34D399);
  static const Color warningLight = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFFBBF24);

  // Dividers
  static const Color dividerLight = Color(0xFFE9E4FF);   // Purple-tinted hairline
  static const Color dividerDark = Color(0xFF1F1840);    // Deep purple hairline

  // Glass
  static const Color glassBorderLight = Color(0x22000000);
  static const Color glassBorderDark = Color(0x22FFFFFF);

  // ── Legacy convenience aliases (kept for backward compat) ─────────────────
  static const double spaceXS = AppSpacing.xs;
  static const double spaceSM = AppSpacing.sm;
  static const double spaceMD = AppSpacing.md;
  static const double spaceLG = AppSpacing.lg;
  static const double spaceXL = AppSpacing.xl;
  static const double spaceXXL = AppSpacing.xxl;
  static const double spaceXXXL = AppSpacing.xxxl;

  static const double radiusSM = AppRadius.sm;
  static const double radiusMD = AppRadius.md;
  static const double radiusLG = AppRadius.lg;
  static const double radiusXL = AppRadius.xl;
  static const double radiusFull = AppRadius.full;

  static const double breakpointMobile = AppBreakpoints.mobile;
  static const double breakpointTablet = AppBreakpoints.tablet;
  static const double breakpointDesktop = AppBreakpoints.desktop;

  static const double minTapTarget = 44;

  // ── Theme Builders ────────────────────────────────────────────────────────
  static ThemeData get light => _buildTheme(brightness: Brightness.light);
  static ThemeData get dark => _buildTheme(brightness: Brightness.dark);

  static ThemeData _buildTheme({required Brightness brightness}) {
    final isLight = brightness == Brightness.light;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: isLight ? primaryLight : primaryDark,
      onPrimary: onPrimary,
      primaryContainer: isLight ? const Color(0xFFEDE9FE) : const Color(0xFF3B1D8A),
      onPrimaryContainer: isLight ? primaryVariantLight : primaryVariantDark,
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
      outlineVariant: isLight ? const Color(0xFFD8D0F8) : const Color(0xFF2D2550),
      shadow: Colors.black.withValues(alpha: 0.1),
      scrim: Colors.black.withValues(alpha: 0.6),
      inverseSurface: isLight ? surfaceDark : surfaceLight,
      onInverseSurface: isLight ? onBackgroundDark : onBackgroundLight,
      inversePrimary: isLight ? primaryDark : primaryLight,
    );

    final textTheme = TextTheme(
      // Display
      displayLarge: GoogleFonts.plusJakartaSans(
        fontSize: 48, fontWeight: FontWeight.w800, letterSpacing: -1.5, height: 1.08,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      displayMedium: GoogleFonts.plusJakartaSans(
        fontSize: 36, fontWeight: FontWeight.w700, letterSpacing: -1.0, height: 1.1,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      displaySmall: GoogleFonts.plusJakartaSans(
        fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.5, height: 1.15,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      // Headline
      headlineLarge: GoogleFonts.plusJakartaSans(
        fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.4, height: 1.2,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      headlineMedium: GoogleFonts.plusJakartaSans(
        fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.3, height: 1.25,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      headlineSmall: GoogleFonts.plusJakartaSans(
        fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: -0.2, height: 1.3,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      // Title
      titleLarge: GoogleFonts.inter(
        fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -0.1, height: 1.4,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0, height: 1.4,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.2, height: 1.4,
        color: isLight ? onSurfaceLight : onSurfaceDark,
      ),
      // Body
      bodyLarge: GoogleFonts.inter(
        fontSize: 16, fontWeight: FontWeight.w400, height: 1.6,
        color: isLight ? onSurfaceLight : onSurfaceDark,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14, fontWeight: FontWeight.w400, height: 1.55,
        color: isLight ? onSurfaceLight : onSurfaceDark,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12, fontWeight: FontWeight.w400, height: 1.5,
        color: isLight ? const Color(0xFF6B5FA8) : const Color(0xFF8B7EC8),
      ),
      // Label
      labelLarge: GoogleFonts.inter(
        fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1,
        color: isLight ? onBackgroundLight : onBackgroundDark,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.3,
        color: isLight ? onSurfaceLight : onSurfaceDark,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.4,
        color: isLight ? const Color(0xFF6B5FA8) : const Color(0xFF8B7EC8),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: isLight ? backgroundLight : backgroundDark,
      dividerColor: isLight ? dividerLight : dividerDark,
      dividerTheme: DividerThemeData(
        color: isLight ? dividerLight : dividerDark,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: isLight ? onBackgroundLight : onBackgroundDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: isLight ? onBackgroundLight : onBackgroundDark,
        ),
        iconTheme: IconThemeData(
          color: isLight ? onSurfaceLight : onSurfaceDark,
          size: 22,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isLight
            ? Colors.white.withValues(alpha: 0.92)
            : const Color(0xFF0E0B18).withValues(alpha: 0.92),
        indicatorColor: isLight
            ? primaryLight.withValues(alpha: 0.12)
            : primaryDark.withValues(alpha: 0.2),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.inter(
              fontSize: 11, fontWeight: FontWeight.w600,
              color: isLight ? primaryLight : primaryDark,
            );
          }
          return GoogleFonts.inter(
            fontSize: 11, fontWeight: FontWeight.w400,
            color: isLight ? onSurfaceLight : onSurfaceDark,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
              color: isLight ? primaryLight : primaryDark,
              size: 22,
            );
          }
          return IconThemeData(
            color: isLight ? onSurfaceLight : onSurfaceDark,
            size: 22,
          );
        }),
        elevation: 0,
        height: 64,
      ),
      cardTheme: CardThemeData(
        color: isLight ? surfaceLight : surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: isLight ? dividerLight : dividerDark,
            width: 1,
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? const Color(0xFFF9F7FF) : const Color(0xFF16112A),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 6,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(
            color: isLight ? dividerLight : dividerDark,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(
            color: isLight ? dividerLight : dividerDark,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(
            color: isLight ? primaryLight : primaryDark,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(
            color: isLight ? errorLight : errorDark,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(
            color: isLight ? errorLight : errorDark,
            width: 1.5,
          ),
        ),
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: isLight ? const Color(0xFF6B5FA8) : const Color(0xFF8B7EC8),
        ),
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: isLight
              ? const Color(0xFF9D8DC8)
              : const Color(0xFF4D4580),
        ),
        errorStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: isLight ? errorLight : errorDark,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isLight ? primaryLight : primaryDark,
          foregroundColor: onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm + 4,
          ),
          minimumSize: const Size(0, AppTheme.minTapTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isLight ? primaryLight : primaryDark,
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isLight ? const Color(0xFFF3F0FF) : const Color(0xFF16112A),
        selectedColor: isLight
            ? primaryLight.withValues(alpha: 0.12)
            : primaryDark.withValues(alpha: 0.2),
        labelStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
        side: BorderSide(color: isLight ? dividerLight : dividerDark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.full)),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return onPrimary;
          }
          return isLight ? const Color(0xFF9D8DC8) : const Color(0xFF4D4580);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isLight ? primaryLight : primaryDark;
          }
          return isLight ? const Color(0xFFE9E4FF) : const Color(0xFF1F1840);
        }),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isLight ? surfaceLight : const Color(0xFF0E0B18),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
        ),
        elevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isLight ? surfaceLight : surfaceElevatedDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isLight ? const Color(0xFF1A0D3D) : const Color(0xFF1E1835),
        contentTextStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: isLight ? primaryLight : primaryDark,
        linearTrackColor: isLight ? const Color(0xFFEDE9FE) : const Color(0xFF1F1840),
        circularTrackColor: isLight ? const Color(0xFFEDE9FE) : const Color(0xFF1F1840),
      ),
    );
  }
}
