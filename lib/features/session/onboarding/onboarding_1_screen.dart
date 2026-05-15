import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';
import 'package:quiet_hours/core/widgets/page_dots.dart';
import 'package:quiet_hours/core/widgets/primary_button.dart';
import 'package:quiet_hours/router/routes.dart';

class Onboarding1Screen  extends StatelessWidget {
  const Onboarding1Screen ({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      
      body: SafeArea(child: Padding(padding: const EdgeInsetsGeometry.symmetric(horizontal: 24),
      
      child: Column(
        children: [
          const Spacer(),

          SvgPicture.asset('assets/illustrations/phone_silent.svg',
          width: 240,
          height: 240,
          ),

          const SizedBox(height: 32),

          Text('Quiet hours blocks distractions while you focus and give you a streak to keep.',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w400,
            color: Color(0xFF555555),

          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          ),

          const Spacer(),

          const PageDots(count: 3, active: 0),
          const SizedBox(height: 24),

          PrimaryButton(label: 'Get Started', onPressed: () => context.push(Routes.onboarding2),
          
          ),

         const SizedBox(height: 24),
        ],
      ),
      ),
      
      ),
      
    );
  }
}