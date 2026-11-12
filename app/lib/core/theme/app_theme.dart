import 'package:flutter/material.dart';

/// Palet warna KulinerNusa — hangat kuliner.
/// Primary : oranye-merah (cabe, bakso, rawon)
/// Secondary: hijau daun pisang / pandan
/// Neutral  : krem/coklat muda (nasi, roti)
class AppColors {
  AppColors._();

  // Seed colors
  static const Color primarySeed = Color(0xFFD84315); // oranye-merah tua
  static const Color secondarySeed = Color(0xFF388E3C); // hijau daun

  // Light manual overrides (opsional)
  static const Color surfaceLight = Color(0xFFFFF8F0); // krem
  static const Color surfaceDark = Color(0xFF1A1210);  // coklat gelap
}

/// ThemeData terang KulinerNusa
ThemeData lightTheme() {
  final base = ColorScheme.fromSeed(
    seedColor: AppColors.primarySeed,
    secondary: AppColors.secondarySeed,
    brightness: Brightness.light,
    surface: AppColors.surfaceLight,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: base,
    scaffoldBackgroundColor: base.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: base.primary,
      foregroundColor: base.onPrimary,
      elevation: 0,
      centerTitle: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: base.primary,
        foregroundColor: base.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    cardTheme: CardThemeData(
      color: base.surfaceContainerLowest,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      filled: true,
    ),
  );
}

/// ThemeData gelap KulinerNusa
ThemeData darkTheme() {
  final base = ColorScheme.fromSeed(
    seedColor: AppColors.primarySeed,
    secondary: AppColors.secondarySeed,
    brightness: Brightness.dark,
    surface: AppColors.surfaceDark,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: base,
    scaffoldBackgroundColor: base.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: base.surface,
      foregroundColor: base.onSurface,
      elevation: 0,
      centerTitle: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: base.primary,
        foregroundColor: base.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    cardTheme: CardThemeData(
      color: base.surfaceContainer,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      filled: true,
    ),
  );
}

