import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFF0D0A18);
  static const surface = Color(0xFF1C1530);
  static const surfaceLight = Color(0xFF2A2045);
  static const purple = Color(0xFF996AFF);
  static const purpleLight = Color(0xFFBF9BFF);
  static const gold = Color(0xFFFFD47D);
  static const white = Color(0xFFF7F4FF);
  static const muted = Color(0xFFB7AFC9);
  static const outline = Color(0xFF433555);
}

abstract final class AppTheme {
  static final dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.purple,
      brightness: Brightness.dark,
      surface: AppColors.surface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.white,
      elevation: 0,
      centerTitle: false,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        color: AppColors.white,
        fontSize: 36,
        fontWeight: FontWeight.w800,
        height: 1.1,
      ),
      headlineMedium: TextStyle(
        color: AppColors.white,
        fontSize: 27,
        fontWeight: FontWeight.w800,
      ),
      titleLarge: TextStyle(
        color: AppColors.white,
        fontSize: 21,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.5),
      bodyMedium: TextStyle(color: AppColors.muted, fontSize: 14, height: 1.5),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surfaceLight,
      contentTextStyle: const TextStyle(color: AppColors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
