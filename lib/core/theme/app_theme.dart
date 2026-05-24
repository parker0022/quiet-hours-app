import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';
import 'package:quiet_hours/data/prefs/prefs_service.dart';

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
  );

  class ThemeModeNotifier extends Notifier<ThemeMode> {

    @override
    ThemeMode build() {
      _loadTheme();
      return ThemeMode.system;
    }
    

    Future<void> _loadTheme() async {
      final theme = await PrefsService.getThemeMode();
      state = _fromString(theme);
    }

    Future<void> setTheme(String theme) async {
      await PrefsService.setThemeMode(theme);
      state = _fromString(theme);
    }

    ThemeMode _fromString (String theme) {
      switch (theme) {
        case 'light':
        return ThemeMode.light;

        case 'dark':
        return ThemeMode.dark;

        default:
        return ThemeMode.system;
      }
    }
  }


class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness:  Brightness.light,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accent,
        surface: AppColors.surface,
        error: AppColors.danger,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),

      iconTheme: const IconThemeData(
        color: AppColors.textPrimary,
      ),

      textTheme: const TextTheme(
        bodyMedium: TextStyle(
          color: AppColors.textPrimary,
        ),
      ),
    );
    
  }


  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        surface: AppColors.surfaceDark,
        error: AppColors.danger,
      ),
      

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bgDark,
        foregroundColor: AppColors.textPrimaryDark,
        elevation: 0,
      ),
      
      iconTheme: const IconThemeData(
        color: AppColors.textPrimaryDark,
      ),

      textTheme: const TextTheme(
        bodyMedium: TextStyle(
          color: AppColors.textPrimaryDark,
        ),
      ),
    );
  }
}