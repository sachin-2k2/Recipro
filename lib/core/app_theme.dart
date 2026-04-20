import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // ── Palette ──────────────────────────────────────────────────
  static const Color primary      = Color(0xFF5B8DEF);
  static const Color primaryLight = Color(0xFFD6E4FF);
  static const Color bgStart      = Color(0xFFEFF4FF);
  static const Color bgEnd        = Color(0xFFF8FAFF);
  static const Color cardColor    = Color(0xFFFFFFFF);
  static const Color textDark     = Color(0xFF1A1F36);
  static const Color textGrey     = Color(0xFF8A94A6);
  static const Color divider      = Color(0xFFE8EEF8);
  static const Color green        = Color(0xFF34C48B);

  // ── Background gradient ──────────────────────────────────────
  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [bgStart, bgEnd],
  );

  // ── Card decoration ──────────────────────────────────────────
  static BoxDecoration cardDecoration = BoxDecoration(
    color: cardColor,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: primary.withOpacity(0.08),
        blurRadius: 20,
        offset: const Offset(0, 6),
      ),
    ],
  );

  // ── Input decoration ─────────────────────────────────────────
  static BoxDecoration inputDecoration = BoxDecoration(
    color: const Color(0xFFF0F4FF),
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: divider),
  );

  // ── ThemeData ────────────────────────────────────────────────
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: bgStart,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        surface: cardColor,
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.dmSansTextTheme(base.textTheme).copyWith(
        displayMedium: GoogleFonts.dmSans(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: textDark,
        ),
        titleLarge: GoogleFonts.dmSans(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textDark,
        ),
        titleMedium: GoogleFonts.dmSans(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
        bodyMedium: GoogleFonts.dmSans(
          fontSize: 13,
          color: textGrey,
        ),
        labelLarge: GoogleFonts.dmSans(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.dmSans(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: textDark,
        ),
        iconTheme: const IconThemeData(color: textDark),
      ),
    );
  }
}