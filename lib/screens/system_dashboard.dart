library system_leveler.screens.system_dashboard;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:system_leveler/core/theme/app_theme.dart';
import 'package:system_leveler/core/theme/persona.dart';
import 'package:system_leveler/models/habit.dart';
import 'package:system_leveler/models/player.dart';
import 'package:system_leveler/models/task.dart';
import 'package:system_leveler/models/reward.dart';
import 'package:system_leveler/providers/habit_provider.dart';
import 'package:system_leveler/providers/player_provider.dart';
import 'package:system_leveler/providers/reward_provider.dart';
import 'package:system_leveler/providers/task_provider.dart';
import 'package:system_leveler/providers/theme_provider.dart';
import 'package:system_leveler/widgets/exp_bar.dart';
import 'package:system_leveler/widgets/habit_card.dart';
import 'package:system_leveler/widgets/level_up_popup.dart';
import 'package:system_leveler/widgets/reward_toast.dart';
import 'package:system_leveler/widgets/task_card.dart';
import 'package:system_leveler/widgets/persona_chip.dart';

/// The "System" dashboard: daily quests (habits + tasks), RPG level/EXP,
/// Persona theming, and the 21-Day Awakening tracker.
/// Styled after Solo Leveling's system interface: dark, immersive, glowing accents.
class SystemDashboard extends ConsumerStatefulWidget {
  const SystemDashboard({super.key});

  @override
  ConsumerState<SystemDashboard> createState() => _SystemDashboardState();
}

class _SystemDashboardState extends ConsumerState<SystemDashboard> {
  final _habitController = TextEditingController();
  final _taskController = TextEditingController();

  int _prevLevel = 1;

  @override
  void initState() {
    super.initState();
    _prevLevel = ref.read(playerProvider).player.level;
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(playerProvider);
    final themeState = ref.watch(themeProvider);
    final habitsAsync = ref.watch(habitProvider);
    final tasksAsync = ref.watch(taskProvider);
    final accent = Theme.of(context).extension<PersonaTheme>() ??
        const PersonaTheme.forPersona(Persona.warrior);

    final player = playerState.player;
    final habits = habitsAsync.valueOrNull ?? [];
    final tasks = tasksAsync.valueOrNull ?? [];

    final activeHabits = habits.where((h) => h.isActive).toList();
    final pendingTasks = tasks.where((t) => !t.isCompleted).toList();
    final completedToday = habits.where((h) => h.lastDoneAt != null).length;

    // Detect level-up -> show celebration popup (once per level change)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentLevel = player?.level ?? 1;
      if (currentLevel > _prevLevel && mounted) {
        _prevLevel = currentLevel;
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => LevelUpPopup(
            newLevel: currentLevel,
            onDismiss: () => Navigator.pop(context),
          ),
        );
      } else if (currentLevel <= _prevLevel) {
        _prevLevel = currentLevel;
      }
    });

    // Show pending reward toasts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pending = ref.read(rewardProvider).pending;
      if (pending.isNotEmpty && mounted) {
        for (final id in pending) {
          final r = RewardCatalog.all.firstWhere((x) => x.id == id);
          showDialog(
            context: context,
            builder: (_) => RewardToast(reward: r, onDismiss: () {
              Navigator.pop(context);
              ref.read(rewardProvider.notifier).dismiss(id);
            }),
          );
        }
      }
    });

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('SYSTEM'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(themeState.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => ref.read(themeProvider.notifier).toggleDarkMode(),
            tooltip: 'Toggle Light/Dark',
          ),
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () => _showPersonaPicker(context),
            tooltip: 'Change Persona',
          ),
          IconButton(
            icon: const Icon(Icons.emoji_events),
            onPressed: () => _showRewardsDialog(context),
            tooltip: 'Rewards & Badges',
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Player header card (RPG stats) - quest log style
          SliverToBoxAdapter(
            child: _PlayerHeader(
              player: player,
              accent: accent,
              isDark: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),

          // Quick add habit - system terminal input
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _habitController,
                      decoration: InputDecoration(
                        hintText: 'New daily quest...',
                        prefixIcon: const Icon(Icons.add_task_outlined),
                      ),
                      onSubmitted: (_) => _addHabit(ref),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => _addHabit(ref),
                      child: const Icon(Icons.add),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),

          // Habits section header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'DAILY QUESTS (21-Day Awakening)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: accent.primary,
                    ),
                  ),
                  Text(
                    '$completedToday / ${activeHabits.length}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: accent.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final habit = activeHabits[index];
                  return HabitCard(
                    habit: habit,
                    accent: accent,
                    onToggle: () => ref.read(habitProvider.notifier).toggleHabit(habit.id),
                    onDelete: () => ref.read(habitProvider.notifier).deleteHabit(habit.id),
                  );
                },
                childCount: activeHabits.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),

          // Tasks section
          if (pendingTasks.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'TASKS',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                    color: accent.primary,
                  ),
                ),
              ),
            ),
          if (pendingTasks.isNotEmpty) const SliverToBoxAdapter(child: SizedBox(height: 12)),
          if (pendingTasks.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final task = pendingTasks[index];
                    return TaskCard(
                      task: task,
                      accent: accent,
                      onToggle: (completed) =>
                          ref.read(taskProvider.notifier).toggleTask(task.id, completed),
                      onDelete: () => ref.read(taskProvider.notifier).deleteTask(task.id),
                    );
                  },
                  childCount: pendingTasks.length,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),

          // Bottom padding for FAB
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: FloatingActionButton.small(
              heroTag: 'add_task',
              onPressed: () => _showAddTaskDialog(context),
              child: const Icon(Icons.checklist),
              tooltip: 'Add Task',
            ),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'add_habit_fab',
            onPressed: () => _addHabit(ref),
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  void _addHabit(WidgetRef ref) {
    final name = _habitController.text.trim();
    if (name.isEmpty) return;
    ref.read(habitProvider.notifier).addHabit(
          name: name,
          persona: themeState.persona.toString(),
        );
    _habitController.clear();
  }

  void _showAddTaskDialog(BuildContext context) {
    _taskController.clear();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New Task'),
        content: TextField(
          controller: _taskController,
          decoration: const InputDecoration(hintText: 'Task title'),
          autofocus: true,
          onSubmitted: (_) => _submitTask(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: _submitTask, child: const Text('Add')),
        ],
      ),
    );
  }

  void _submitTask() {
    final title = _taskController.text.trim();
    if (title.isEmpty) return;
    ref.read(taskProvider.notifier).addTask(title: title);
    Navigator.pop(context);
    _taskController.clear();
  }

  void _showPersonaPicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Choose Persona'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: Persona.values.map((p) {
            return ListTile(
              leading: PersonaChip(persona: p, size: 24),
              title: Text(PersonaTheme.personaLabel(p)),
              trailing: themeState.persona == p
                  ? const Icon(Icons.check, color: Colors.white)
                  : null,
              onTap: () {
                final current = ref.read(playerProvider).player;
                ref.read(playerProvider.notifier)
                    .setPlayer(current.copyWith(persona: p));
                ref.read(themeProvider.notifier).setPersona(p);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showRewardsDialog(BuildContext context) {
    final unlocked = ref.read(rewardProvider).unlocked;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rewards & Badges'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: RewardCatalog.all.length,
            itemBuilder: (context, i) {
              final r = RewardCatalog.all[i];
              final isUnlocked = unlocked.any((u) => u.id == r.id);
              return ListTile(
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: isUnlocked
                      ? accent.primary
                      : const Color(0xFF2A2C34),
                  child: Icon(r.icon,
                      color: isUnlocked ? Colors.white : Colors.white38, size: 20),
                ),
                title: Text(r.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isUnlocked
                          ? null
                          : Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                    )),
                subtitle: Text(r.description,
                    style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(isUnlocked ? 0.7 : 0.3),
                    )),
                trailing: isUnlocked
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : const Icon(Icons.lock_outline, color: Colors.grey),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }
}

/// Player RPG header: level, EXP bar, name, streak.
class _PlayerHeader extends ConsumerWidget {
  final Player? player;
  final PersonaTheme accent;
  final bool isDark;

  const _PlayerHeader({
    required this.player,
    required this.accent,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = player;
    final name = p?.name ?? 'Awakener';
    final level = p?.level ?? 1;
    final expProgress = p?.expProgress ?? 0.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.outline, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: accent.glow.withOpacity(0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: accent.primaryContainer.withOpacity(0.3),
                  shape: BoxShape.circle,
                  border: Border.all(color: accent.outline, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'A',
                    style: TextStyle(
                      color: accent.primary,
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.onSurface,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        PersonaChip(persona: p?.persona ?? Persona.warrior, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'LEVEL $level  •  ${p?.totalAwakenings ?? 0} Awakening${p?.totalAwakenings == 1 ? '' : 's'}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: accent.secondary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: expProgress,
              minHeight: 10,
              backgroundColor: accent.outline.withOpacity(0.3),
              valueColor: AlwaysStoppedAnimation(accent.primary),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'EXP ${p?.exp ?? 0} / ${p?.expToNext ?? 100}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceMuted,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                'Next level',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceMuted,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
