import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

abstract final class AppTheme {
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primarySage,
      onPrimary: AppColors.darkText,
      secondary: AppColors.butterYellow,
      onSecondary: AppColors.darkText,
      tertiary: AppColors.yellowAccent,
      onTertiary: AppColors.darkText,
      error: Color(0xFFB3261E),
      onError: AppColors.whiteCards,
      surface: AppColors.whiteCards,
      onSurface: AppColors.darkText,
      outline: AppColors.borders,
      surfaceContainerHighest: AppColors.lightSage,
    ),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.darkText,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: AppColors.whiteCards,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.borders),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primarySage,
        foregroundColor: AppColors.darkText,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.borders),
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        color: AppColors.darkText,
        fontSize: 44,
        height: 1.12,
        fontWeight: FontWeight.w600,
      ),
      headlineMedium: TextStyle(
        color: AppColors.darkText,
        fontSize: 28,
        height: 1.2,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: TextStyle(
        color: AppColors.darkText,
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(
        color: AppColors.darkText,
        fontSize: 16,
        height: 1.6,
      ),
      bodyMedium: TextStyle(
        color: AppColors.darkText,
        fontSize: 14,
        height: 1.5,
      ),
    ),
  );
}
