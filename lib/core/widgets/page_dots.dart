import 'package:flutter/widgets.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';

class PageDots  extends StatelessWidget {
  final int count;
  final int active;

  const PageDots ({
    super.key,
    required this.count,
    required this.active,
    });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == active;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal:4 ),
          width: isActive ? 20:8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive
            ? AppColors.textPrimary
            : const Color(0xFFDDDDDD),
            borderRadius: BorderRadius.circular(100),
          ),
        );

      }),
    );
  }
}