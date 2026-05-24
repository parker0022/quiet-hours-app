// ignore_for_file: unnecessary_underscores

import 'package:go_router/go_router.dart';
// import 'package:path/path.dart';
import 'package:quiet_hours/features/paywall/paywall_screen.dart';
import 'package:quiet_hours/features/session/active_session_screen.dart';
import 'package:quiet_hours/features/session/onboarding/onboarding_1_screen.dart';
import 'package:quiet_hours/features/session/onboarding/onboarding_2_screen.dart';
import 'package:quiet_hours/features/session/onboarding/onboarding_3_screen.dart';
import 'package:quiet_hours/features/session/onboarding/permissions_screen.dart';
import 'package:quiet_hours/features/session/session_complete_screen.dart';
import 'package:quiet_hours/features/settings/settings_screen.dart';
import 'package:quiet_hours/features/stats/stats_screen.dart';
import 'package:quiet_hours/home/home_screen.dart';
import 'package:quiet_hours/router/routes.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quiet_hours/features/paywall/manage_subscription_screen.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: Routes.onboarding1,

    redirect: (context, state) async {
      final prefs = await SharedPreferences.getInstance();
      final onboardingComplete =
          prefs.getBool('onboarding_complete') ?? false;

      if (onboardingComplete &&
          state.matchedLocation.startsWith('/onboarding')) {
        return Routes.home;
      }

      if (!onboardingComplete &&
          !state.matchedLocation.startsWith('/onboarding')) {
        return Routes.onboarding1;
      }

      return null;
    },

    routes: [
      GoRoute(
        path: Routes.onboarding1,
        builder: (_, __) => const Onboarding1Screen(),
      ),
      GoRoute(
        path: Routes.onboarding2,
        builder: (_, __) => const Onboarding2Screen(),
      ),
      GoRoute(
        path: Routes.onboarding3,
        builder: (_, __) => const Onboarding3Screen(),
      ),
      GoRoute(
        path: Routes.permissions,
        builder: (_, __) => const PermissionsScreen(),
      ),
      GoRoute(
        path: Routes.home,
        builder: (_, __) => const HomeScreen(),
      ),  

      GoRoute(
        path: Routes.activeSession,
        builder: (context, state) {
          final duration = state.extra as int? ?? 50;
          return ActiveSessionScreen(durationMin: duration);
        }
      ),
      
      GoRoute(
        path: Routes.sessionComplete,
        builder: (_, __) => const SessionCompleteScreen(),
      ),
      GoRoute(
        path: Routes.stats,
        builder: (_, __) => const StatsScreen(),
      ),
      GoRoute(
        path: Routes.settings,
        builder: (_, __) => const SettingsScreen(),
      ),
      GoRoute(
        path: Routes.paywall,
        builder: (_, __) => const PaywallScreen(),
      ),
      GoRoute(
        path: Routes.manageSubscription,
        builder: (_, __) =>
            const ManageSubscriptionScreen(),
      ),
    ],
  );
}