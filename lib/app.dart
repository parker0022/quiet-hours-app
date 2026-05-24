import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quiet_hours/core/theme/app_theme.dart';
import 'package:quiet_hours/router/app_router.dart';

class App  extends ConsumerWidget {
  const App ({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Quiet Hours',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: createRouter(),
    );
  }
}