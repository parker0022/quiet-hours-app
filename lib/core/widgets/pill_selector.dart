import 'package:flutter/material.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';
import 'package:quiet_hours/core/theme/app_text_styles.dart';

class PillSelector  extends StatelessWidget {
  final List <int> options;
  final int selected;
  final ValueChanged<int> onSelected;

  const PillSelector ({super.key,
  required this.options,
  required this.selected,
  required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: options.map((option) {
        final isSelected = option == selected;
        return GestureDetector(
          onTap:() => onSelected(option),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10,
            ),

            decoration: BoxDecoration(
              color: isSelected
              ? AppColors.textPrimary
              : Colors.transparent,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: isSelected
                ? AppColors.textPrimary
                : const Color(0xFFDDDDDD),
                width: 1.5,
              ),
            ),

            child: Text('$option',
            style: AppTextStyles.body.copyWith(
              color: isSelected
              ? AppColors.textPrimaryDark
              : AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            ),
          ),
        );
      }).toList(),
    );
  }
}