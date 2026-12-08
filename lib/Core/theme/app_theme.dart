
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

class AppTheme {
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.secondary,
      onSecondary: AppColors.text,
      tertiary: AppColors.accent,
      onTertiary: AppColors.text,
      surface: AppColors.surface,
      onSurface: AppColors.text,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,

      textTheme: const TextTheme(
        headlineLarge: AppTypography.heading,
        titleLarge: AppTypography.subtitle,
        bodyLarge: AppTypography.body,
        bodySmall: AppTypography.caption,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        centerTitle: true,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.text,
        ),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
      ),

      dropdownMenuTheme: const DropdownMenuThemeData(
        menuStyle: MenuStyle(
          elevation: WidgetStatePropertyAll(0),
          shadowColor: WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    const darkBackground = Color(0xFF202D29);
    const darkSurface = Color(0xFF2D3B35);
    const lightText = Color(0xFFF8F0E2);
    const lightPeach = Color(0xFFFFB4A5);
    const lightSage = Color(0xFFB6CFA8);
    const lightYellow = Color(0xFFE9C96A);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: lightSage,
      brightness: Brightness.dark,
    ).copyWith(
      primary: lightPeach,
      onPrimary: darkBackground,
      secondary: lightSage,
      onSecondary: darkBackground,
      tertiary: lightYellow,
      onTertiary: darkBackground,
      surface: darkSurface,
      onSurface: lightText,
      primaryContainer: const Color(0xFF713F38),
      onPrimaryContainer: lightText,
      secondaryContainer: const Color(0xFF435B48),
      onSecondaryContainer: lightText,
      tertiaryContainer: const Color(0xFF5C4D28),
      onTertiaryContainer: lightText,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkBackground,

      textTheme: const TextTheme(
        headlineLarge: AppTypography.heading,
        titleLarge: AppTypography.subtitle,
        bodyLarge: AppTypography.body,
        bodySmall: AppTypography.caption,
      ).apply(
        bodyColor: lightText,
        displayColor: lightText,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        foregroundColor: lightText,
        elevation: 0,
        centerTitle: true,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: lightSage,
          foregroundColor: darkBackground,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: lightSage,
        ),
      ),

      popupMenuTheme: const PopupMenuThemeData(
        color: darkSurface,
        elevation: 0,
        shadowColor: Colors.transparent,
      ),

      dropdownMenuTheme: const DropdownMenuThemeData(
        menuStyle: MenuStyle(
          elevation: WidgetStatePropertyAll(0),
          shadowColor: WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
    );
  }
}
