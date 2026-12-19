import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'database/app_database.dart';
import 'providers/app_providers.dart';
import 'services/app_services.dart';
import 'services/firebase_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final savedTheme = preferences.getString('theme_mode');
  final savedPersona = preferences.getString('persona');
  await AppServices.initialize();
  await FirebaseService().initialize();

  final initialTheme = savedTheme == ThemeMode.light.name
      ? ThemeMode.light
      : ThemeMode.dark;
  final initialPersona = savedPersona == Persona.aesthetic.name
      ? Persona.aesthetic
      : Persona.warrior;

  runApp(
    ProviderScope(
      overrides: [
        themeModeProvider.overrideWith(() => ThemeModeNotifier(initialTheme)),
        personaProvider.overrideWith(() => PersonaNotifier(initialPersona)),
        onboardingCompleteProvider.overrideWith(
          () => OnboardingNotifier(
            preferences.getBool('onboarding_complete') ?? false,
          ),
        ),
      ],
      child: const SystemLevelerApp(),
    ),
  );
}

class SystemLevelerApp extends ConsumerWidget {
  const SystemLevelerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final persona = ref.watch(personaProvider);
    ref.listen(connectivityProvider, (previous, next) {
      next.whenData((results) async {
        final connected = results.any(
          (result) => result != ConnectivityResult.none,
        );
        if (!connected) return;
        final syncStatus = ref.read(syncStatusProvider.notifier);
        syncStatus.set(true);
        await ref.read(syncServiceProvider).synchronize();
        syncStatus.set(false);
      });
    });

    return MaterialApp(
      title: 'SystemLeveler',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: buildAppTheme(mode: ThemeMode.light, persona: persona),
      darkTheme: buildAppTheme(mode: ThemeMode.dark, persona: persona),
      home: ref.watch(onboardingCompleteProvider)
          ? const SystemDashboard()
          : const OnboardingScreen(),
    );
  }
}

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final persona = ref.watch(personaProvider);
    final themeMode = ref.watch(themeModeProvider);
    final systemTheme = Theme.of(context).extension<SystemThemeExtension>()!;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 32),
                Icon(Icons.auto_awesome, size: 64, color: systemTheme.accent),
                const SizedBox(height: 24),
                Text(
                  'AWAKEN THE SYSTEM',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose the interface that reflects your path.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Text(
                  'PERSONA',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: systemTheme.accent,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                for (final option in Persona.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: OutlinedButton(
                      onPressed: () =>
                          ref.read(personaProvider.notifier).select(option),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(72),
                        side: BorderSide(
                          color: persona == option
                              ? option.accent
                              : Theme.of(context).colorScheme.outline,
                          width: persona == option ? 2 : 1,
                        ),
                        backgroundColor: persona == option
                            ? option.accent.withValues(alpha: 0.12)
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            option == Persona.warrior
                                ? Icons.shield_outlined
                                : Icons.auto_awesome_outlined,
                            color: option.accent,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              option.label,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (persona == option)
                            Icon(Icons.check_circle, color: option.accent),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text('Dark mode'),
                  value: themeMode == ThemeMode.dark,
                  onChanged: (enabled) {
                    final nextMode = enabled ? ThemeMode.dark : ThemeMode.light;
                    ref.read(themeModeProvider.notifier).set(nextMode);
                  },
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () async {
                    await completeOnboarding(persona, themeMode);
                    ref.read(onboardingCompleteProvider.notifier).complete();
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Enter the System'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SystemDashboard extends ConsumerStatefulWidget {
  const SystemDashboard({super.key});

  @override
  ConsumerState<SystemDashboard> createState() => _SystemDashboardState();
}

class _SystemDashboardState extends ConsumerState<SystemDashboard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final habits = ref.watch(habitsProvider);
    final tasks = ref.watch(tasksProvider);
    final entries = ref.watch(journalEntriesProvider);
    final themeMode = ref.watch(themeModeProvider);
    final persona = ref.watch(personaProvider);
    final systemTheme = Theme.of(context).extension<SystemThemeExtension>()!;
    final rpgStats = ref.watch(rpgStatsProvider);
    final isSyncing = ref.watch(syncStatusProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SYSTEM // DAILY QUESTS',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2),
        ),
        actions: [
          IconButton(
            tooltip: 'Switch persona',
            onPressed: () {
              final nextPersona = persona == Persona.warrior
                  ? Persona.aesthetic
                  : Persona.warrior;
              ref.read(personaProvider.notifier).select(nextPersona);
              savePersona(nextPersona);
            },
            icon: Icon(Icons.person_outline, color: systemTheme.accent),
          ),
          IconButton(
            tooltip: 'Switch theme',
            onPressed: () {
              final nextMode = themeMode == ThemeMode.dark
                  ? ThemeMode.light
                  : ThemeMode.dark;
              ref.read(themeModeProvider.notifier).set(nextMode);
              saveThemeMode(nextMode);
            },
            icon: Icon(
              themeMode == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: switch (_selectedIndex) {
          0 => habits.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) =>
                Center(child: Text('System database error: $error')),
            data: (items) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _AwakeningHeader(
                  persona: persona,
                  accent: systemTheme.accent,
                  level: rpgStats.level,
                  exp: rpgStats.exp,
                  isSyncing: isSyncing,
                ),
                const SizedBox(height: 16),
                for (final habit in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _QuestCard(habit: habit),
                  ),
              ],
            ),
          ),
          1 => tasks.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) =>
                Center(child: Text('System database error: $error')),
            data: (items) => _TaskList(tasks: items),
          ),
          _ => entries.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) =>
                Center(child: Text('System database error: $error')),
            data: (items) => _JournalList(
              entries: items,
              onEdit: (entry) =>
                  _showJournalEditor(context, ref, entry: entry),
            ),
          ),
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            selectedIcon: Icon(Icons.bolt),
            label: 'Quests',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_note_outlined),
            selectedIcon: Icon(Icons.edit_note),
            label: 'Journal',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_selectedIndex == 0) {
            _showAddHabit(context, ref);
          } else if (_selectedIndex == 1) {
            _showAddTask(context, ref);
          } else {
            _showJournalEditor(context, ref);
          }
        },
        icon: const Icon(Icons.add),
        label: Text(
          _selectedIndex == 0
              ? 'New Quest'
              : _selectedIndex == 1
              ? 'New Task'
              : 'New Entry',
        ),
      ),
    );
  }

  Future<void> _showAddHabit(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create daily quest'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Habit name'),
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (title == null || title.isEmpty) return;
    await ref.read(appDatabaseProvider).addHabit(title);
    ref.invalidate(habitsProvider);
  }

  Future<void> _showAddTask(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create task'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Task name'),
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (title == null || title.isEmpty) return;
    await ref.read(appDatabaseProvider).addTask(title);
    ref.invalidate(tasksProvider);
  }

  Future<void> _showJournalEditor(
    BuildContext context,
    WidgetRef ref, {
    JournalEntry? entry,
  }) async {
    final titleController = TextEditingController(text: entry?.title ?? '');
    final bodyController = TextEditingController(text: entry?.body ?? '');
    final result = await showDialog<({String title, String body})?>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(entry == null ? 'Write journal entry' : 'Edit journal entry'),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bodyController,
                minLines: 4,
                maxLines: 8,
                decoration: const InputDecoration(
                  labelText: 'Reflection',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop((
              title: titleController.text.trim(),
              body: bodyController.text.trim(),
            )),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    titleController.dispose();
    bodyController.dispose();
    if (result == null || result.title.isEmpty) return;

    final database = ref.read(appDatabaseProvider);
    if (entry == null) {
      await database.addJournalEntry(result.title, result.body);
    } else {
      await database.updateJournalEntry(entry, result.title, result.body);
    }
    ref.invalidate(journalEntriesProvider);
  }
}

class _AwakeningHeader extends StatelessWidget {
  const _AwakeningHeader({
    required this.persona,
    required this.accent,
    required this.level,
    required this.exp,
    required this.isSyncing,
  });

  final Persona persona;
  final Color accent;
  final int level;
  final int exp;
  final bool isSyncing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.55)),
        gradient: LinearGradient(
          colors: [accent.withValues(alpha: 0.18), Colors.transparent],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '21-DAY AWAKENING',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: accent,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${persona.label} Path',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text('Level $level  //  $exp EXP'),
          if (isSyncing) ...[
            const SizedBox(height: 8),
            const Text('SYSTEM SYNC IN PROGRESS'),
          ],
        ],
      ),
    );
  }
}

class _TaskList extends ConsumerWidget {
  const _TaskList({required this.tasks});

  final List<QuestTask> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (tasks.isEmpty) {
      return const Center(
        child: Text('No tasks yet. Create one for today\'s mission.'),
      );
    }

    final systemTheme = Theme.of(context).extension<SystemThemeExtension>()!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'TASKS',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: systemTheme.accent,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        for (final task in tasks)
          Card(
            child: ListTile(
              leading: Checkbox(
                value: task.completed,
                onChanged: (_) async {
                  await ref.read(appDatabaseProvider).toggleTask(task);
                  ref.invalidate(tasksProvider);
                },
              ),
              title: Text(
                task.title,
                style: TextStyle(
                  decoration:
                      task.completed ? TextDecoration.lineThrough : null,
                ),
              ),
              trailing: IconButton(
                tooltip: 'Delete task',
                onPressed: () async {
                  await ref.read(appDatabaseProvider).deleteTask(task.id);
                  ref.invalidate(tasksProvider);
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ),
          ),
      ],
    );
  }
}

class _JournalList extends ConsumerWidget {
  const _JournalList({required this.entries, required this.onEdit});

  final List<JournalEntry> entries;
  final void Function(JournalEntry entry) onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (entries.isEmpty) {
      return const Center(
        child: Text('No journal entries yet. Record a daily reflection.'),
      );
    }

    final systemTheme = Theme.of(context).extension<SystemThemeExtension>()!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'DAILY JOURNAL',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: systemTheme.accent,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        for (final entry in entries)
          Card(
            child: InkWell(
              onTap: () => onEdit(entry),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.title,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete entry',
                          onPressed: () async {
                            await ref
                                .read(appDatabaseProvider)
                                .deleteJournalEntry(entry.id);
                            ref.invalidate(journalEntriesProvider);
                          },
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                    if (entry.body.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(entry.body),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _QuestCard extends ConsumerWidget {
  const _QuestCard({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final systemTheme = Theme.of(context).extension<SystemThemeExtension>()!;
    final progress = habit.streak / habit.targetDays;
    final rpgStats = ref.watch(rpgStatsProvider);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          final previousLevel = rpgStats.level;
          await ref.read(appDatabaseProvider).toggleHabit(habit);
          ref.invalidate(habitsProvider);
          await ref.read(habitsProvider.future);
          final nextStats = ref.read(rpgStatsProvider);
          if (nextStats.level > previousLevel) {
            await AppServices.showLevelUp(level: nextStats.level);
          }
          await AppServices.updateHomeWidget(
            level: nextStats.level,
            completedToday: nextStats.completedToday,
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      habit.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        decoration: habit.completedToday
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: habit.completedToday
                          ? systemTheme.accent
                          : systemTheme.accentSoft,
                      border: Border.all(color: systemTheme.accent),
                    ),
                    child: habit.completedToday
                        ? const Icon(Icons.check, size: 18)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: systemTheme.accentSoft,
                  color: systemTheme.accent,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Streak ${habit.streak} / ${habit.targetDays}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
