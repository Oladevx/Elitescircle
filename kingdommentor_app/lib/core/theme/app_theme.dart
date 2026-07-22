import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand Palette - Luxurious Kingdom Gold & Deep Midnight Navy
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color darkGold = Color(0xFFA67C00);
  static const Color lightGold = Color(0xFFFBE8A6);
  static const Color glowingGold = Color(0xFFFFD700);

  static const Color deepNavy = Color(0xFF070F1E);
  static const Color surfaceNavy = Color(0xFF0F1C2E);
  static const Color cardNavy = Color(0xFF16273E);
  static const Color glassBorder = Color(0x33D4AF37);

  static const Color textLight = Color(0xFFF8FAFC);
  static const Color textMuted = Color(0xFF94A3B8);

  static const Color accentPurple = Color(0xFF8B5CF6);
  static const Color successGreen = Color(0xFF10B981);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color warningAmber = Color(0xFFF59E0B);

  // Linear Gradients
  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFF5D77F), Color(0xFFD4AF37), Color(0xFFA67C00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1A2B42), Color(0xFF111E30)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF1E3A8A), Color(0xFF070F1E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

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
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.5),
        centerTitle: false,
        iconTheme: const IconThemeData(color: primaryGold),
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: textLight,
          letterSpacing: 0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardNavy,
        elevation: 8,
        shadowColor: Colors.black.withOpacity(0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: glassBorder, width: 1.2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGold,
          foregroundColor: Colors.black,
          elevation: 6,
          shadowColor: primaryGold.withOpacity(0.4),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryGold,
          side: const BorderSide(color: primaryGold, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 16,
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
          borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryGold, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: errorRed, width: 2),
        ),
        labelStyle: const TextStyle(color: textMuted),
        hintStyle: const TextStyle(color: textMuted),
      ),
      textTheme: baseTextTheme.copyWith(
        headlineLarge: GoogleFonts.outfit(color: textLight, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: -0.5),
        headlineMedium: GoogleFonts.outfit(color: textLight, fontSize: 28, fontWeight: FontWeight.bold),
        titleLarge: GoogleFonts.outfit(color: textLight, fontSize: 22, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.inter(color: textLight, fontSize: 16, height: 1.5),
        bodyMedium: GoogleFonts.inter(color: textMuted, fontSize: 14, height: 1.5),
      ),
    );
  }
}
