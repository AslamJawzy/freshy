import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants.dart';
import 'core/theme.dart';
import 'providers/core_providers.dart';
import 'providers/theme_provider.dart';
import 'ui/screens/splash_screen.dart';

/// FRESHY - Juice Bar App. CI6330 Coursework 2 by Aslam.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const FreshyApp(),
  ));
}

class FreshyApp extends ConsumerWidget {
  const FreshyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listens to the dark mode switch (special feature 2).
    final isDark = ref.watch(darkModeProvider);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}
