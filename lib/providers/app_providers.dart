import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import '../services/firebase_service.dart';
import '../services/sync_service.dart';
import '../theme/app_theme.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

final syncServiceProvider = Provider<SyncService>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return SyncService(database);
});

final connectivityProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

final syncStatusProvider = NotifierProvider<SyncStatusNotifier, bool>(
  SyncStatusNotifier.new,
);

class SyncStatusNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool syncing) => state = syncing;
}

final habitsProvider = FutureProvider<List<Habit>>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  final habits = await database.getAllHabits();
  if (habits.isEmpty) {
    await database.addHabit('Morning training');
    await database.addHabit('Read for 20 minutes');
    await database.addHabit('Journal one reflection');
    return database.getAllHabits();
  }
  return habits;
});

final tasksProvider = FutureProvider<List<QuestTask>>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  return database.getAllTasks();
});

final journalEntriesProvider = FutureProvider<List<JournalEntry>>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  return database.getAllJournalEntries();
});

final rpgStatsProvider = Provider<({int exp, int level, int completedToday})>((ref) {
  final habits = ref.watch(habitsProvider).value ?? const <Habit>[];
  final tasks = ref.watch(tasksProvider).value ?? const <QuestTask>[];
  final entries =
      ref.watch(journalEntriesProvider).value ?? const <JournalEntry>[];
  final streakExp = habits.fold<int>(0, (sum, habit) => sum + habit.streak);
  final taskExp = tasks.where((task) => task.completed).length * 10;
  final journalExp = entries.isEmpty ? 0 : entries.length * 5;
  final exp = streakExp * 10 + taskExp + journalExp;
  final level = exp == 0 ? 1 : (exp ~/ 100) + 1;
  final completedToday =
      habits.where((habit) => habit.completedToday).length +
      tasks.where((task) => task.completed).length;
  return (exp: exp, level: level, completedToday: completedToday);
});

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  ThemeModeNotifier([this.initialMode = ThemeMode.dark]);

  final ThemeMode initialMode;

  @override
  ThemeMode build() => initialMode;

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }

  void set(ThemeMode mode) => state = mode;
}

final personaProvider = NotifierProvider<PersonaNotifier, Persona>(
  PersonaNotifier.new,
);

class PersonaNotifier extends Notifier<Persona> {
  PersonaNotifier([this.initialPersona = Persona.warrior]);

  final Persona initialPersona;

  @override
  Persona build() => initialPersona;

  void select(Persona persona) => state = persona;
}

final onboardingCompleteProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);

class OnboardingNotifier extends Notifier<bool> {
  OnboardingNotifier([this.initialValue = false]);

  final bool initialValue;

  @override
  bool build() => initialValue;

  void complete() => state = true;
}

Future<void> saveThemeMode(ThemeMode mode) async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.setString('theme_mode', mode.name);
}

Future<void> savePersona(Persona persona) async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.setString('persona', persona.name);
}

Future<void> completeOnboarding(Persona persona, ThemeMode mode) async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.setString('persona', persona.name);
  await preferences.setString('theme_mode', mode.name);
  await preferences.setBool('onboarding_complete', true);
}
