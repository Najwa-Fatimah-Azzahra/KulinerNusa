import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

export 'app_colors.dart';

ThemeData lightTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.brown,
    onPrimary: Colors.white,
    primaryContainer: AppColors.cream,
    onPrimaryContainer: AppColors.brownDark,
    secondary: AppColors.orange,
    onSecondary: AppColors.brownDark,
    secondaryContainer: AppColors.yellow,
    onSecondaryContainer: AppColors.brownDark,
    surface: AppColors.background,
    onSurface: AppColors.ink,
    surfaceContainerLowest: AppColors.surface,
    surfaceContainer: AppColors.creamSoft,
    outline: AppColors.border,
    error: AppColors.danger,
    onError: Colors.white,
  );

  final fontFamily = GoogleFonts.plusJakartaSans().fontFamily;
  final baseText = ThemeData.light(useMaterial3: true).textTheme.apply(
        fontFamily: fontFamily,
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      );
  final textTheme = baseText.copyWith(
    headlineLarge: baseText.headlineLarge?.copyWith(fontWeight: FontWeight.w800, color: AppColors.ink),
    headlineMedium: baseText.headlineMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.ink),
    headlineSmall: baseText.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.ink),
    titleLarge: baseText.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: AppColors.ink),
    titleMedium: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: AppColors.ink),
    titleSmall: baseText.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: AppColors.brown),
    labelLarge: baseText.labelLarge?.copyWith(fontWeight: FontWeight.w600, color: AppColors.ink),
    labelMedium: baseText.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: AppColors.muted),
    bodyLarge: baseText.bodyLarge?.copyWith(fontWeight: FontWeight.w400, color: AppColors.ink),
    bodyMedium: baseText.bodyMedium?.copyWith(fontWeight: FontWeight.w400, color: AppColors.ink),
    bodySmall: baseText.bodySmall?.copyWith(fontWeight: FontWeight.w400, color: AppColors.muted),
  );

  return ThemeData(
    useMaterial3: true,
    fontFamily: fontFamily,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    canvasColor: AppColors.background,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.plusJakartaSans(
        color: AppColors.ink,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.brown,
        foregroundColor: Colors.white,
        minimumSize: const Size(44, 48),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brown,
        foregroundColor: Colors.white,
        minimumSize: const Size(44, 48),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.brown,
        backgroundColor: AppColors.surface,
        minimumSize: const Size(44, 48),
        side: const BorderSide(color: AppColors.brown, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.brown, width: 1.5),
      ),
      labelStyle: const TextStyle(color: AppColors.muted, fontSize: 14, fontWeight: FontWeight.w600),
      hintStyle: const TextStyle(color: AppColors.muted, fontSize: 14),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.brown,
      side: BorderSide(color: AppColors.border),
      shape: StadiumBorder(),
      labelStyle: TextStyle(color: AppColors.ink, fontSize: 13, fontWeight: FontWeight.w600),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: AppColors.brown,
      inactiveTrackColor: AppColors.creamSoft,
      thumbColor: AppColors.brown,
      overlayColor: Color(0x26632713),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      elevation: 0,
      indicatorColor: AppColors.cream,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected ? AppColors.brown : AppColors.muted,
        );
      }),
    ),
  );
}

ThemeData darkTheme() => lightTheme();
