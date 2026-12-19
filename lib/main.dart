library system_leveler.main;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:system_leveler/core/theme/app_theme.dart';
import 'package:system_leveler/core/theme/persona.dart';
import 'package:system_leveler/firebase_options.dart';
import 'package:system_leveler/providers/player_provider.dart';
import 'package:system_leveler/providers/theme_provider.dart';
import 'package:system_leveler/screens/onboarding_screen.dart';
import 'package:system_leveler/screens/system_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase is optional for offline-first use. Initialize only when real
  // firebase_options.dart is configured; otherwise the app runs fully offline.
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptionsPlaceholder.options,
    );
  } catch (_) {
    // No real Firebase config yet — continue offline-only.
  }

  runApp(const ProviderScope(child: SystemLevelerApp()));
}

class SystemLevelerApp extends ConsumerWidget {
  const SystemLevelerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    final isDark = themeState.isDarkMode;
    final persona = themeState.persona;

    final theme = isDark
        ? AppTheme.darkTheme(persona)
        : AppTheme.lightTheme(persona);

    return MaterialApp(
      title: 'SystemLeveler',
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: AppTheme.darkTheme(persona),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const _Router(),
    );
  }
}

class _Router extends ConsumerWidget {
  const _Router();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerProvider);
    final player = playerState.player;
    // Show onboarding until a persona is chosen / name set.
    final showOnboarding = player.name.isEmpty;
    return showOnboarding ? const OnboardingScreen() : const SystemDashboard();
  }
}
