import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {

  static const _onboardingComplete = 'onboarding_complete';
  static const _defaultDuration = 'default_duration';
  static const _soundOnComplete = 'sound_on_complete';
  static const _vibrateOnComplete = 'vibrate_on_complete';
  static const _themeMode = 'theme_mode';
  static const _activeSession = 'active_session';
  static const _softPaywallShown = 'soft_paywall_shown';
  static const _analyticsOptIn = 'analytics_opt_in';



  static Future<bool> isOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingComplete) ?? false;
  }

  static Future<void> setOnboardingComplete(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingComplete, value);
  }





  static Future<int> getDefaultDuration() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_defaultDuration) ?? 50;
  }

  static Future<void> setDefaultDuration(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_defaultDuration, value);
  }





  static Future<bool> getSoundOnComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_soundOnComplete) ?? true;
  }

  static Future<void> setSoundOnComplete(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundOnComplete, value);
  }





  static Future<bool> getVibrateOnComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_vibrateOnComplete) ?? true;
  }

  static Future <void> setVibrateOnComplete(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_vibrateOnComplete, value);
  }





  static Future <String> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeMode) ?? 'system';
  }

  static Future<void> setThemeMode(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeMode, value);
  }





  static Future<String?> getActiveSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_activeSession);
  }

  static Future<void> setActiveSession(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeSession, value);
  }

  static Future <void> clearActiveSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeSession);
  }




  static Future<bool> isSoftPaywallShown() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_softPaywallShown) ?? false;
  }

  static Future<void> setSoftPaywallShown(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_softPaywallShown, value);
  }





  static Future<bool> isAnalyticsOptIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_analyticsOptIn) ?? true;
  }

  static Future <void> setAnalyticsOptIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_analyticsOptIn, value);
  }




  static Future<void> deleteAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}