import 'package:flutter/material.dart';

/// Palet warna KulinerNusa — tema Warm Terracotta & Soft Cream (sesuai mockup).
class AppColors {
  AppColors._();

  // Warna Utama
  static const Color primary = Color(0xFFC84825); // Warm Terracotta / Merah Rempah
  static const Color primaryDark = Color(0xFFA83618);
  static const Color primaryLight = Color(0xFFFDEEE9); // Terracotta sangat lembut

  // Warna Aksen / Sekunder
  static const Color secondary = Color(0xFF2E6B4D); // Forest Green Muted (Acak, Rute)
  static const Color secondaryLight = Color(0xFFE4F2EA);

  // Latar Belakang & Permukaan
  static const Color background = Color(0xFFFBF8F2); // Soft Warm Cream
  static const Color surface = Color(0xFFFFFFFF); // Kartu putih bersih
  static const Color surfaceMuted = Color(0xFFF6F2EA); // Background abu-krem halus

  // Garis Tepi (Border)
  static const Color border = Color(0xFFEAE5DC); // Border tipis lembut
  static const Color borderFocused = Color(0xFFC84825);

  // Teks
  static const Color textPrimary = Color(0xFF2D2522); // Espresso Charcoal
  static const Color textSecondary = Color(0xFF7A726D); // Muted warm grey
  static const Color textMuted = Color(0xFFA09993);
}

/// ThemeData terang KulinerNusa (Flat, Clean, & Aesthetic)
ThemeData lightTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.primaryLight,
    onPrimaryContainer: AppColors.primaryDark,
    secondary: AppColors.secondary,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.secondaryLight,
    onSecondaryContainer: Color(0xFF0F3822),
    surface: AppColors.background,
    onSurface: AppColors.textPrimary,
    surfaceContainerLowest: AppColors.surface,
    surfaceContainer: AppColors.surfaceMuted,
    outline: AppColors.border,
    error: Color(0xFFBA1A1A),
    onError: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    canvasColor: AppColors.background,

    // AppBar bersih & senada latar belakang
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),

    // Kartu flat dengan border tipis dan sudut membulat 16px
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
    ),

    // Tombol Utama (Terracotta membulat 14px)
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      ),
    ),

    // Tombol Garis Tepi
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),

    // Input form field yang bersih (latar putih, border abu lembut)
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
        borderSide: const BorderSide(color: AppColors.borderFocused, width: 1.5),
      ),
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
    ),

    // Bottom Navigation Bar
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      elevation: 3,
      indicatorColor: AppColors.primaryLight,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: AppColors.primary);
        }
        return const IconThemeData(color: AppColors.textSecondary);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          );
        }
        return const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          color: AppColors.textSecondary,
        );
      }),
    ),
  );
}

/// ThemeData gelap KulinerNusa (opsional fallback)
ThemeData darkTheme() {
  return lightTheme(); // Gunakan konsistensi light theme untuk keselarasan mockup
}
