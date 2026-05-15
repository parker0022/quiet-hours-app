import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';
import 'package:quiet_hours/core/theme/app_text_styles.dart';
import 'package:quiet_hours/core/widgets/page_dots.dart';
import 'package:quiet_hours/core/widgets/primary_button.dart';
import 'package:quiet_hours/router/routes.dart';
// import 'package:quiet_hours/features/session/onboarding/onboarding_3_screen.dart';
// import 'package:quiet_hours/router/routes.dart';

class Onboarding2Screen  extends StatelessWidget {
  const Onboarding2Screen ({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
          children: [

            const Spacer(),

            SvgPicture.asset('assets/illustrations/calendar_streak.svg',
            width: 240,
            height: 240,
            ),
            const SizedBox(height: 32),

            Text('Build a focus streak.',
            style: AppTextStyles.h1),

            SizedBox(height: 12),

            Text('One session a day, that\'s it. Watch your streak grown and focus sharpen.',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w400,
              color: Color(0xFF555555),
            ),
            textAlign: TextAlign.center,

            ),
            const SizedBox(height: 32),

          _FeatureRow(
              icon: Icons.access_time,
              text: 'Pick 25, 50 or 90 minutes.',
              
          ),

          _FeatureRow(
            icon: Icons.local_fire_department, 
            text: 'Earn a streak day for every completed session.'
            
          ),

          _FeatureRow(
            icon: Icons.bar_chart, 
            text: 'See your week at a glance.'
            
          ),

          const Spacer(),

          const PageDots(count: 3, active: 1),

          const SizedBox(height: 24),

          PrimaryButton(label: 'Next', onPressed: () => context.push(Routes.onboarding3),
          ),

          const SizedBox(height: 24),

          
          ],
          ),
        ),
        ),
    );
  }
}

class _FeatureRow  extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureRow ({
  required this.icon,
  required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 24, color: AppColors.accent,
        ),
        const SizedBox(width: 12),

        Expanded(child: Text(text, style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: AppColors.textPrimary,
        ),))
      ],
    );
  }
}