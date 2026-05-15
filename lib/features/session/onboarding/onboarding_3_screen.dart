import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';
import 'package:quiet_hours/core/theme/app_text_styles.dart';
import 'package:quiet_hours/core/widgets/page_dots.dart';
import 'package:quiet_hours/core/widgets/primary_button.dart';
import 'package:quiet_hours/router/routes.dart';

class Onboarding3Screen  extends StatelessWidget {
  const Onboarding3Screen ({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [

            const Spacer(),

            SvgPicture.asset('assets/illustrations/lock_phone.svg',
            width: 240,
            height: 240,
            ),
            const SizedBox(height: 32),

            Text('Your data stays on your phone.',
            style: AppTextStyles.h1,
            textAlign: TextAlign.center,
            ),

            const Text('No accounts. No servers. No tracking. Sessions sync to your iCloud or Google Drive automatically.',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w400,
              color: Color(0xFF555555),
            ),
            textAlign: TextAlign.center,
            ),

            const SizedBox(height: 32),


            _BulletRow(text: 'We never see your sessions.'),

            const SizedBox(height: 12),


            _BulletRow(text: 'No Login Required'),

            const SizedBox(height: 12),
            

            _BulletRow(text: 'Delete the app and your data is gone.'),

            const Spacer(),



            const PageDots(count: 3, active: 2),

            const SizedBox(height: 24),


            PrimaryButton(label: 'Continue', onPressed: () => context.go(Routes.permissions),
            ),

            const SizedBox(height: 24),


            
          ],
        ),
      )),

    );
  }
}

class _BulletRow extends StatelessWidget {
  final String text;

  const _BulletRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.circle,
        size: 6,
        color: Color(0xFF555555),
        ),
        const SizedBox(width: 12),

        Text(text, 
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: Color(0xFF555555),
        ),
        ),
      ],

    );
  }
}






// import 'package:flutter/material.dart';

// class Onboarding3Screen  extends StatelessWidget {
//   const Onboarding3Screen ({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return const Scaffold(
//       body: Center(
//         child: Text('Onboarding 3'),
        
//       ),
//     );
//   }
// }