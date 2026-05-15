import 'package:flutter/material.dart';
// import 'package:quiet_hours/core/app_text_styles.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';
import 'package:quiet_hours/core/theme/app_text_styles.dart';

class PrimaryButton  extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;


  const PrimaryButton ({super.key,
  required this.label,
  required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: AnimatedScale(
        scale: onPressed != null? 1.0 : 0.97, 
        duration: const Duration(milliseconds: 100),

        child: ElevatedButton(onPressed: onPressed, style: ElevatedButton.styleFrom(backgroundColor: AppColors.textPrimary, foregroundColor: AppColors.textPrimaryDark,
        textStyle: AppTextStyles.button,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        elevation: 0,
        ),

        child: Text(label),
        ),
        ),

    );
  }
}