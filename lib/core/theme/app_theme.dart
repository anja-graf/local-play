import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

class AppTheme {
  // LIGHT THEME
  static ThemeData get lightTheme {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.forestGreen,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.coral,
          onPrimary: AppColors.darkText,
          secondary: AppColors.sage,
          onSecondary: AppColors.darkText,
          tertiary: AppColors.goldenYellow,
          surface: AppColors.cream,
          onSurface: AppColors.darkText,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: AppTypography.textTheme,

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.darkText,
        elevation: 0,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.sage,
          foregroundColor: AppColors.darkText,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.forestGreen),
      ),

      popupMenuTheme: const PopupMenuThemeData(
        color: AppColors.cream,
        textStyle: TextStyle(color: AppColors.darkText),
      ),

      dropdownMenuTheme: const DropdownMenuThemeData(
        textStyle: TextStyle(color: AppColors.darkText),
      ),
    );
  }

  // DARK THEME
  static ThemeData get darkTheme {
    const background = Color(0xFF202D29);
    const surface = Color(0xFF2D3B35);

    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.sage,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFFFFB4A5),
          onPrimary: AppColors.darkText,
          secondary: const Color(0xFFB6CFA8),
          onSecondary: AppColors.darkText,
          tertiary: const Color(0xFFE9C96A),
          surface: surface,
          onSurface: AppColors.lightText,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,

      textTheme: ThemeData.dark().textTheme
          .copyWith(
            bodyLarge: const TextStyle(fontSize: 16),
            bodyMedium: const TextStyle(fontSize: 15),
            bodySmall: const TextStyle(fontSize: 14),
            labelSmall: const TextStyle(fontSize: 13),
            labelMedium: const TextStyle(fontSize: 14),
          )
          .apply(
            bodyColor: AppColors.lightText,
            displayColor: AppColors.lightText,
          ),

      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: AppColors.lightText,
        elevation: 0,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.sage,
          foregroundColor: AppColors.darkText,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.lightText),
      ),

      popupMenuTheme: const PopupMenuThemeData(
        color: surface,
        textStyle: TextStyle(color: AppColors.lightText),
      ),

      dropdownMenuTheme: const DropdownMenuThemeData(
        textStyle: TextStyle(color: AppColors.lightText),
      ),
    );
  }

  // HIGH CONTRAST THEME
  static ThemeData highContrastTheme(ThemeData base, {required bool dark}) {
    final background = dark ? Colors.black : Colors.white;
    final foreground = dark ? Colors.white : Colors.black;

    final colorScheme = base.colorScheme.copyWith(
      primary: foreground,
      onPrimary: background,
      secondary: foreground,
      onSecondary: background,
      tertiary: foreground,
      onTertiary: background,
      surface: background,
      onSurface: foreground,
      outline: foreground,
      outlineVariant: foreground,
      primaryContainer: background,
      onPrimaryContainer: foreground,
      secondaryContainer: background,
      onSecondaryContainer: foreground,
      tertiaryContainer: background,
      onTertiaryContainer: foreground,
    );

    return base.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,

      textTheme: base.textTheme.apply(
        bodyColor: foreground,
        displayColor: foreground,
      ),

      primaryTextTheme: base.primaryTextTheme.apply(
        bodyColor: foreground,
        displayColor: foreground,
      ),

      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: background,
        foregroundColor: foreground,
        surfaceTintColor: background,
      ),

      iconTheme: base.iconTheme.copyWith(color: foreground),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: foreground,
          foregroundColor: background,
          disabledBackgroundColor: background,
          disabledForegroundColor: foreground,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: foreground, width: 2),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: foreground),
      ),

      dividerTheme: DividerThemeData(color: foreground, thickness: 1),

      popupMenuTheme: PopupMenuThemeData(
        color: background,
        textStyle: TextStyle(color: foreground),
        elevation: 0,
      ),

      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: TextStyle(color: foreground),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(background),
          elevation: const WidgetStatePropertyAll(0),
        ),
      ),
    );
  }
}
