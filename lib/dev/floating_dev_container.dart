import 'package:flutter/material.dart';

import 'package:quiet_hours/core/theme/app_colors.dart';
import 'package:quiet_hours/core/theme/app_text_styles.dart';

class FloatingDevContainer extends StatefulWidget {
  const FloatingDevContainer({
    required this.label,
    required this.initialOffset,
    required this.child,
    super.key,
  });

  final String label;
  final Offset initialOffset;
  final Widget child;

  @override
  State<FloatingDevContainer> createState() => _FloatingDevContainerState();
}

class _FloatingDevContainerState extends State<FloatingDevContainer> {
  late Offset _offset = widget.initialOffset;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _offset.dx,
      top: _offset.dy,
      child: Material(
        color: Colors.transparent,
        child: GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              _offset += details.delta;
            });
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.danger.withValues(alpha: 0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.label,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.danger,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  widget.child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
