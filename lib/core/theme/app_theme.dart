import 'package:flutter/material.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: ColorScheme.light(
        primary: AppColors.accent,
        surface: AppColors.surface,
        error: AppColors.danger,
      )
    );
    
  }

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bgDark,
      colorScheme: ColorScheme.dark(
        primary: AppColors.accent,
        surface: AppColors.surfaceDark,
        error: AppColors.danger,
      )
    );
  }
}