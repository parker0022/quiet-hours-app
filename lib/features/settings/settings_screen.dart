import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';
import 'package:quiet_hours/core/theme/app_text_styles.dart';
import 'package:quiet_hours/data/prefs/prefs_service.dart';
import 'package:quiet_hours/main.dart';
import 'package:quiet_hours/router/routes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quiet_hours/core/theme/app_theme.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {

  
  int _defaultDuration = 50;
  bool _soundOnComplete = true;
  bool _vibrateOnComplete = true;
  String _themeMode = 'system';
  bool _analyticsOptIn = true;
  bool _isLoading = true;

  final InAppReview _inAppReview = InAppReview.instance;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final duration = await PrefsService.getDefaultDuration();
    final sound = await PrefsService.getSoundOnComplete();
    final vibrate = await PrefsService.getVibrateOnComplete();
    final theme = await PrefsService.getThemeMode();
    final analytics = await PrefsService.isAnalyticsOptIn();

    if (mounted) {
      setState(() {
        _defaultDuration = duration;
        _soundOnComplete = sound;
        _vibrateOnComplete = vibrate;
        _themeMode = theme;
        _analyticsOptIn = analytics;
        _isLoading = false;
        
      });
    }
  }


  
  Future<void> _deleteAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete all data?'),
        content: const Text(
          'This will delete all sessions and reset the app. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.danger,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // delete drift database
    
    await database.delete(database.sessions).go();

      // clear all prefs
      await PrefsService.deleteAllData();

      // go to onboarding
      if (mounted) context.go(Routes.onboarding1);
    }
  }

  Future<void> _rateApp() async {
    if(await _inAppReview.isAvailable()) {
      await _inAppReview.requestReview();

    } else {
      await _inAppReview.openStoreListing(
        appStoreId: 'YOUR_APP_STORE_ID',
      );
    }
  }
  

  // Future<void> _launchUrl(String url) async {
  //   final uri = Uri.parse(url);
  //   if (await (uri)) {
  //     uri,
  //     mode: 
  //   }
  // }


  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: Text(
          'Settings',
          style: AppTextStyles.h2,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 16,
        ),
        children: [

          // PLAN section
          _SectionHeader(title: 'PLAN'),
          _SettingsCard(
            child: ListTile(
              title: const Text('Quiet Hours Free'),
              trailing: FilledButton(
                onPressed: () =>
                    context.push(Routes.paywall),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.textPrimary,
                ),
                child: const Text('Upgrade to Pro'),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // SESSION section
          _SectionHeader(title: 'SESSION'),
          _SettingsCard(
            child: Column(
              children: [

                // Default duration
                ListTile(
                  title: const Text('Default duration'),
                  trailing: Text(
                    '$_defaultDuration min',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  onTap: () => _showDurationPicker(),
                ),

                _Divider(),

                // Sound on completion
                ListTile(
                  title: const Text('Sound on completion'),
                  trailing: Switch(
                    value: _soundOnComplete,
                    onChanged: (value) async {
                      setState(() {
                        _soundOnComplete = value;
                      });
                      await PrefsService
                          .setSoundOnComplete(value);
                    },
                  ),
                ),

                _Divider(),

                // Vibrate on completion
                ListTile(
                  title: const Text(
                    'Vibrate on completion',
                  ),
                  trailing: Switch(
                    value: _vibrateOnComplete,
                    onChanged: (value) async {
                      setState(() {
                        _vibrateOnComplete = value;
                      });
                      await PrefsService
                          .setVibrateOnComplete(value);
                    },
                  ),
                ),

                _Divider(),

                // Custom durations — Pro only
                ListTile(
                  title: Row(
                    children: [
                      const Text('Custom durations'),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.lock_outline,
                        size: 16,
                        color: AppColors.textTeritary,
                      ),
                    ],
                  ),
                  onTap: () =>
                      context.push(Routes.paywall),
                ),

                _Divider(),

                // Blocked apps — Pro only
                ListTile(
                  title: Row(
                    children: [
                      const Text('Blocked apps'),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.lock_outline,
                        size: 16,
                        color: AppColors.textTeritary,
                      ),
                    ],
                  ),
                  onTap: () =>
                      context.push(Routes.paywall),
                ),

              ],
            ),
          ),

          const SizedBox(height: 24),

          // APPEARANCE section
          _SectionHeader(title: 'APPEARANCE'),
          _SettingsCard(

            child: Column(
              children: [
                ListTile(
                  title: const Text('System'),
                  trailing: _themeMode == 'system'
                  ? const Icon(Icons.check,
                  color: AppColors.accent,
                  )
                  : null,

                  onTap: () async {
                    setState(() => _themeMode = 'system');
                    ref
                        .read(themeModeProvider.notifier)
                        .setTheme('system');
                  },
                ),

                _Divider(),

                ListTile(
                  title: const Text('Light'),
                  trailing: _themeMode == 'light'
                  ? const Icon(Icons.check,
                  color: AppColors.accent,
                  )
                  : null,

                  onTap: () async {
                    setState(() => _themeMode = 'light');
                    ref
                        .read(themeModeProvider.notifier)
                        .setTheme('light');
                  },
                ),

                _Divider(),

                ListTile(
                  title: const Text('Dark'),
                  trailing: _themeMode == 'dark'
                  ? const Icon(
                  Icons.check,
                  color: AppColors.accent,
                  )
                  : null,

                  onTap: () async {
                    setState(() => _themeMode = 'dark');
                   ref
                        .read(themeModeProvider.notifier)
                        .setTheme('dark');
                  },
                ),

              ],
            ),

            
          ),

          const SizedBox(height: 24),

          // DATA section
          _SectionHeader(title: 'DATA'),
          _SettingsCard(
            child: Column(
              children: [

                // Export sessions — Pro only
                ListTile(
                  title: Row(
                    children: [
                      const Text('Export sessions (CSV)'),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.lock_outline,
                        size: 16,
                        color: AppColors.textTeritary,
                      ),
                    ],
                  ),
                  onTap: () =>
                      context.push(Routes.paywall),
                ),

                _Divider(),

                // Delete all data
                ListTile(
                  title: const Text(
                    'Delete all data',
                    style: TextStyle(
                      color: AppColors.danger,
                    ),
                  ),
                  onTap: _deleteAllData,
                ),

              ],
            ),
          ),

          const SizedBox(height: 24),

          // ABOUT section
          _SectionHeader(title: 'ABOUT'),
          _SettingsCard(
            child: Column(
              children: [

                // Analytics
                ListTile(
                  title: const Text(
                    'Share anonymous usage stats',
                  ),
                  trailing: Switch(
                    value: _analyticsOptIn,
                    onChanged: (value) async {
                      setState(() {
                        _analyticsOptIn = value;
                      });
                      await PrefsService
                          .setAnalyticsOptIn(value);
                    },
                  ),
                ),

                _Divider(),

                // Rate app
                ListTile(
                  title: const Text('Rate Quiet Hours'),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppColors.textTeritary,
                  ),
                  onTap: () {
                    // will add in_app_review later
                  },
                ),

                _Divider(),

                // Privacy policy
                ListTile(
                  title: const Text('Privacy policy'),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppColors.textTeritary,
                  ),
                  onTap: () {
                    // will add url_launcher later
                  },
                ),

                _Divider(),

                // Terms of service
                ListTile(
                  title: const Text('Terms of service'),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppColors.textTeritary,
                  ),
                  onTap: () {
                    // will add url_launcher later
                  },
                ),

                _Divider(),

                // Contact support
                ListTile(
                  title: const Text('Contact support'),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppColors.textTeritary,
                  ),
                  onTap: () {
                    // will add url_launcher later
                  },
                ),

              ],
            ),
          ),

          const SizedBox(height: 16),

          // Version footer
          const Center(
            child: Text(
              'Version 1.0.0 (build 1)',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textTeritary,
              ),
            ),
          ),

          const SizedBox(height: 32),

        ],
      ),
    );
  }

  // duration picker dialog
  Future<void> _showDurationPicker() async {
    final selected = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Default duration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [25, 50, 90].map((duration) {
            return ListTile(
              title: Text('$duration min'),
              leading: Radio<int>(
                value: duration,
                groupValue: _defaultDuration,
                onChanged: (value) =>
                    Navigator.pop(context, value),
              ),
            );
          }).toList(),
        ),
      ),
    );

    if (selected != null) {
      setState(() {
        _defaultDuration = selected;
      });
      await PrefsService.setDefaultDuration(selected);
    }
  }
}

// Section header widget
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 8,
        left: 4,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// Settings card widget
class _SettingsCard extends StatelessWidget {
  final Widget child;

  const _SettingsCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.divider,
          width: 1,
        ),
      ),
      child: child,
    );
  }
}

// Divider widget
class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: AppColors.divider,
    );
  }
}