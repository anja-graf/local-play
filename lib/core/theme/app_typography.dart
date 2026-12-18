import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTypography {
  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(
      color: AppColors.darkText,
      fontWeight: FontWeight.bold,
    ),
    displayMedium: TextStyle(
      color: AppColors.darkText,
      fontWeight: FontWeight.bold,
    ),
    headlineLarge: TextStyle(
      color: AppColors.darkText,
      fontWeight: FontWeight.bold,
    ),
    headlineMedium: TextStyle(
      color: AppColors.darkText,
      fontWeight: FontWeight.bold,
    ),
    titleLarge: TextStyle(
      color: AppColors.darkText,
      fontWeight: FontWeight.w600,
    ),
    titleMedium: TextStyle(
      color: AppColors.darkText,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(color: AppColors.darkText, fontSize: 16),
    bodyMedium: TextStyle(color: AppColors.darkText, fontSize: 15),
    bodySmall: TextStyle(color: AppColors.darkText, fontSize: 14),
    labelSmall: TextStyle(color: AppColors.darkText, fontSize: 13),
    labelMedium: TextStyle(color: AppColors.darkText, fontSize: 14),
  );
}
