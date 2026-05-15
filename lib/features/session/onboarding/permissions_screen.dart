import 'package:flutter/material.dart';
// import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';
import 'package:quiet_hours/core/theme/app_text_styles.dart';
import 'package:quiet_hours/core/widgets/app_card.dart';
import 'package:quiet_hours/core/widgets/primary_button.dart';
import 'package:quiet_hours/data/blocker/blocker_service.dart';
import 'package:quiet_hours/router/routes.dart';
import 'package:shared_preferences/shared_preferences.dart';


class PermissionsScreen  extends StatefulWidget {
  const PermissionsScreen ({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> 
  with WidgetsBindingObserver {

    bool _notificationsGranted = false;
    bool _appBlockingGranted = false;

    @override
    void initState() {
      super.initState();
      WidgetsBinding.instance.addObserver(this);
      _checkPermissions();
    }

    @override
    void dispose() {
      WidgetsBinding.instance.removeObserver(this);
      super.dispose();
    }


    @override
    void didChangeAppLifecycleState(AppLifecycleState state) {
      if (state == AppLifecycleState.resumed) {
        _checkPermissions();
      }
    }


    Future <void> _checkPermissions() async {
      final notifications = await Permission.notification.status;

      final dndGranted = await BlockerService.isDndPermissionGranted();

      setState(() {
        _notificationsGranted = notifications.isGranted ||
          notifications.isLimited;
        _appBlockingGranted = dndGranted;
        
      });
    }

    Future <void> _requestNotifications() async {
      final status = await Permission.notification.status;

    if(status.isPermanentlyDenied) {
      await openAppSettings();
    
    } else {
      final result = await Permission.notification.request();

      setState(() {
        _notificationsGranted = result.isGranted;
      });
    }
    
    }

    Future <void> _requestAppBlocking() async {
      await BlockerService.openDndSettings();
    }

    void _onDone() async{ 
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarding_complete', true);

      if(mounted) context.go(Routes.home);
      
    }

@override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const SizedBox(height: 32),

            Text('A couple of permissions', 
            style: AppTextStyles.h1,
            ),

            const SizedBox(height: 12),


            const Text('We need these so Quiet hours actually work.',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w400,
              color: Color(0xFF555555),
              
            ),
            ),
            const SizedBox(height: 32),

            AppCard(
              child: Row(
              children: [

                const Icon(Icons.notifications_outlined,
                size: 32,
                color: AppColors.accent,
                ),

                const SizedBox(width: 16),

                const Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text('Notifications',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    ),
                    SizedBox(height: 4),

                    Text('So we can ping you when your session ends. We send nothing else',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blueGrey,
                    ),
                    ),
                  ],
                ),
                ),

                const SizedBox(width: 12),

                _notificationsGranted

                ? const Row(
                  children: [
                    Icon(Icons.check_circle,
                    color: AppColors.success,
                    size: 20,
                    ),
                    SizedBox(width: 4),

                    Text('Enabled', 
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.success,
                      fontWeight: FontWeight.w500,

                    ),
                    ),
                  ],
                )

                :OutlinedButton(onPressed: _requestNotifications, 
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                ),

                
                child: const Text('Enable', style: TextStyle(fontWeight: FontWeight.w400),),
                ),

              ],
            ),
            ),

            const SizedBox(height: 16),

            AppCard(child: Row(
              children: [

                const Icon(Icons.shield_outlined,
                size: 32,
                color: AppColors.accent,
                ),

                const SizedBox(width: 16),

                const Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('App Blocking', style: TextStyle(
                      fontSize: 17, 
                      fontWeight: FontWeight.w600, 
                      color: AppColors.textPrimary,
                    ),
                    ),

                    SizedBox(height: 4),

                    Text('So we can pause distracting apps during a session.',
                    style: TextStyle(
                      fontSize: 17,
                      color: Color(0xFF555555),
                    ),
                    ),
                  ],
                ),
                ),
                const SizedBox(width: 12),

                _appBlockingGranted
                ? const Row(
                  children: [
                    Icon(Icons.check_circle, color: AppColors.success,
                    size: 20,
                    ),
                    SizedBox(width: 4),

                    Text('Enabled',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.success,
                      fontWeight: FontWeight.w500,
                    ),
                    ),
                  ],
                )

                :OutlinedButton(onPressed: _requestAppBlocking, 
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  )
                ),

                child: const Text('Enable', style: TextStyle(fontWeight: FontWeight.w400),),
                ),

              ],
            ),
            ),

            const Spacer(),

            PrimaryButton(label: 'Done', 
            onPressed: _notificationsGranted ?
            _onDone: null,

            ),
            const SizedBox(height: 12),


            if(_notificationsGranted)
            Center(
              child: TextButton(onPressed: _onDone, 
              child: const Text('Skip for now',
              style: TextStyle(fontSize: 14, color: Color(0xFF888888),
              ),
              ),
              ),
            ),


            const SizedBox(height: 24),
          ],
           ),
        ),
        ),
    );
  }
}