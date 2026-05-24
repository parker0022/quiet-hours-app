import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quiet_hours/app.dart';
import 'package:quiet_hours/data/db/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

// global database instance
final database = AppDatabase();

void main() async {
  // must be first
  WidgetsFlutterBinding.ensureInitialized();

  // initialize shared preferences
  await SharedPreferences.getInstance();

  runApp(
    const ProviderScope(
      child: App(),
    ),
  );
}
