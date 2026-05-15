import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:quiet_hours/core/theme/app_theme.dart';
import 'package:quiet_hours/router/app_router.dart';

class App  extends StatelessWidget {
  const App ({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Quiet Hours',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      routerConfig: createRouter(),
    );
  }
}