import 'package:flutter/material.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';

class AppTextStyles {
  static const display = TextStyle(
    fontSize: 96,
    fontWeight: FontWeight.w200,
    color: AppColors.textPrimary,
  );

  static const h1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
  );

  static const h2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w500,
  );

  static const body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static const button = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

}