import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'core/providers/shared_prefs_provider.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ---- Firebase ----
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ---- Hive (offline cache) ----
  await Hive.initFlutter();
  await Hive.openBox<String>(AppConstants.jobsCacheBox);
  await Hive.openBox<bool>(AppConstants.bookmarksBox);
  await Hive.openBox<String>(AppConstants.applicationsBox);
  await Hive.openBox(AppConstants.settingsBox);

  // ---- Shared preferences (theme, onboarding flags) ----
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const JobPortalApp(),
    ),
  );
}
