import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens ported from the Claude Design prototype (`tokens.js`).
/// Single source of truth for colors, type, radius, and chunky kid-style shadows.
class AppColors {
  AppColors._();

  // Backgrounds
  static const bg = Color(0xFFFFF4E6);
  static const bgSoft = Color(0xFFFFF9F0);
  static const bgDeep = Color(0xFFF7E5C8);
  static const surface = Color(0xFFFFFFFF);

  // Text
  static const ink = Color(0xFF3D2C1E);
  static const inkSoft = Color(0xFF7A5C42);
  static const inkMuted = Color(0xFFB89A7A);
  static const line = Color(0xFFF2DBB6);

  // Brand
  static const orange = Color(0xFFFF8B3D);
  static const orangeDeep = Color(0xFFE96A12);
  static const pink = Color(0xFFFF6F91);
  static const pinkSoft = Color(0xFFFFB7C5);
  static const purple = Color(0xFF7B5EA7);
  static const purpleDeep = Color(0xFF5A3F86);
  static const mint = Color(0xFF4ECDC4);
  static const mintDeep = Color(0xFF2BAFA5);
  static const yellow = Color(0xFFFFC93C);
  static const yellowDeep = Color(0xFFE8A916);
  static const sky = Color(0xFF5BC8F7);
  static const coral = Color(0xFFFF6B6B);
  static const green = Color(0xFF6BC95C);
  static const greenDeep = Color(0xFF3FA02E);

  // Tajwid colors
  static const tajGhunnah = Color(0xFFE63946);
  static const tajMadd = Color(0xFF2EC4B6);
  static const tajQalqalah = Color(0xFFF4A261);
  static const tajIdgham = Color(0xFF06A77D);
  static const tajIkhfa = Color(0xFF9D4EDD);
}

class AppRadius {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 32;
  static const double pill = 999;
}

class AppFonts {
  AppFonts._();

  static TextStyle display({
    double size = 16,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.ink,
    double? height,
    double? letterSpacing,
    List<Shadow>? shadows,
  }) {
    return GoogleFonts.fredoka(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      shadows: shadows,
    );
  }

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.ink,
    double? height,
    FontStyle? fontStyle,
    double? letterSpacing,
    TextDecoration? decoration,
  }) {
    return GoogleFonts.nunito(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      decoration: decoration,
    );
  }

  static TextStyle arabic({
    double size = 28,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double? height,
  }) {
    return GoogleFonts.scheherazadeNew(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }
}

/// Helper to build a chunky "kid-style" drop shadow (offset down, no blur).
BoxShadow chunkyShadow(Color color, {double dy = 6}) =>
    BoxShadow(color: color, offset: Offset(0, dy), blurRadius: 0);

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.orange,
      primary: AppColors.orange,
      secondary: AppColors.purple,
      surface: AppColors.surface,
    ),
    textTheme: GoogleFonts.nunitoTextTheme(),
    splashFactory: NoSplash.splashFactory,
  );
}
