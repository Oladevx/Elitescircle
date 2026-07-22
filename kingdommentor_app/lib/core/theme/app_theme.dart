import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ─── Brand Palette ───────────────────────────────────────────────────────
  static const Color primaryGold   = Color(0xFFD4AF37);
  static const Color darkGold      = Color(0xFFA67C00);
  static const Color lightGold     = Color(0xFFFBE8A6);
  static const Color glowingGold   = Color(0xFFFFD700);
  static const Color accentAmber   = Color(0xFFF59E0B);

  static const Color deepNavy      = Color(0xFF060D1A);
  static const Color surfaceNavy   = Color(0xFF0C1829);
  static const Color cardNavy      = Color(0xFF111F33);
  static const Color elevatedNavy  = Color(0xFF172641);
  static const Color glassBorder   = Color(0x33D4AF37);
  static const Color glassBorderBright = Color(0x66D4AF37);

  static const Color textLight     = Color(0xFFF1F5FB);
  static const Color textMuted     = Color(0xFF7D8FAB);
  static const Color textSubtle    = Color(0xFF4A5E7A);

  static const Color accentPurple  = Color(0xFF8B5CF6);
  static const Color accentBlue    = Color(0xFF3B82F6);
  static const Color successGreen  = Color(0xFF10B981);
  static const Color errorRed      = Color(0xFFEF4444);
  static const Color warningAmber  = Color(0xFFF59E0B);

  // Shimmer colors
  static const Color shimmerBase   = Color(0xFF111F33);
  static const Color shimmerHighlight = Color(0xFF1E3452);

  // ─── Gradients ───────────────────────────────────────────────────────────
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFF5D77F), Color(0xFFD4AF37), Color(0xFFA67C00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradientVertical = LinearGradient(
    colors: [Color(0xFFF5D77F), Color(0xFFD4AF37)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1A2B42), Color(0xFF0E1E32)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF0C1E3E), Color(0xFF060D1A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient deepHeroGradient = LinearGradient(
    colors: [Color(0xFF0D1F40), Color(0xFF07101F), Color(0xFF060D1A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.6, 1.0],
  );

  static const LinearGradient prayerGradient = LinearGradient(
    colors: [Color(0xFF1A0D33), Color(0xFF060D1A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient goldGlowGradient = LinearGradient(
    colors: [Color(0x40D4AF37), Color(0x00D4AF37)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ─── Box Shadows / Glow Effects ──────────────────────────────────────────
  static List<BoxShadow> get goldGlow => [
    BoxShadow(color: primaryGold.withOpacity(0.35), blurRadius: 20, spreadRadius: 0),
    BoxShadow(color: primaryGold.withOpacity(0.12), blurRadius: 40, spreadRadius: 0),
  ];

  static List<BoxShadow> get softGlow => [
    BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 8)),
  ];

  static List<BoxShadow> get cardShadow => [
    BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10)),
    BoxShadow(color: primaryGold.withOpacity(0.05), blurRadius: 40, spreadRadius: 0),
  ];

  // ─── Theme Data ──────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    final baseTextTheme = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);

    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: deepNavy,
      primaryColor: primaryGold,
      colorScheme: const ColorScheme.dark(
        primary: primaryGold,
        secondary: lightGold,
        surface: cardNavy,
        background: deepNavy,
        error: errorRed,
        onPrimary: Colors.black,
        onSurface: textLight,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceNavy,
        elevation: 0,
        shadowColor: Colors.transparent,
        centerTitle: false,
        iconTheme: const IconThemeData(color: primaryGold),
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textLight,
          letterSpacing: 0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardNavy,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: glassBorder, width: 1.2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGold,
          foregroundColor: Colors.black,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.outfit(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryGold,
          side: const BorderSide(color: primaryGold, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.outfit(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceNavy,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.10)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.10)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryGold, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: errorRed, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: errorRed, width: 1.8),
        ),
        labelStyle: const TextStyle(color: textMuted),
        hintStyle: const TextStyle(color: textSubtle),
        prefixIconColor: primaryGold,
        suffixIconColor: textMuted,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: GoogleFonts.outfit(color: textLight, fontSize: 56, fontWeight: FontWeight.w800, letterSpacing: -1.5, height: 1.1),
        displayMedium: GoogleFonts.outfit(color: textLight, fontSize: 44, fontWeight: FontWeight.w800, letterSpacing: -1, height: 1.15),
        headlineLarge: GoogleFonts.outfit(color: textLight, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: -0.5),
        headlineMedium: GoogleFonts.outfit(color: textLight, fontSize: 28, fontWeight: FontWeight.bold),
        headlineSmall: GoogleFonts.outfit(color: textLight, fontSize: 22, fontWeight: FontWeight.w700),
        titleLarge: GoogleFonts.outfit(color: textLight, fontSize: 20, fontWeight: FontWeight.w600),
        titleMedium: GoogleFonts.outfit(color: textLight, fontSize: 16, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.inter(color: textLight, fontSize: 16, height: 1.6),
        bodyMedium: GoogleFonts.inter(color: textMuted, fontSize: 14, height: 1.6),
        bodySmall: GoogleFonts.inter(color: textSubtle, fontSize: 12, height: 1.5),
        labelLarge: GoogleFonts.outfit(color: textLight, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }
}
