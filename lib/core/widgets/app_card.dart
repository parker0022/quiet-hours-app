import 'package:flutter/material.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';

class AppCard  extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AppCard ({super.key,
  required this.child,
  this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.divider,
          width: 1,
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withBlue(0),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],

      ),
      child: child,
    );
  }
}