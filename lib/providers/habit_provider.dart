library system_leveler.providers.habit_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/database/daos/habit_dao.dart';
import '../models/habit.dart';
import '../models/player.dart';
import '../models/reward.dart';

/// Habit provider manages CRUD + completion logic (21-day awakening, streaks, EXP).
class HabitNotifier extends StateNotifier<AsyncValue<List<HabitModel>>> {
  final HabitDao _dao;
  final Ref _ref;
  HabitNotifier(this._dao, this._ref) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    final rows = await _dao.getAllHabits();
    state = AsyncValue.data(rows.map(HabitModel.fromTable).toList());
  }

  Future<void> addHabit({
    required String name,
    String? description,
    String? persona,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final habit = HabitModel(
      id: id,
      name: name,
      description: description,
      persona: persona,
      createdAt: DateTime.now(),
    );
    await _dao.insertHabit(habit.toCompanion());
    await load();
  }

  /// Toggle a habit's completion for today.
  /// Streak rules:
  /// - First completion: streak = 1
  /// - Done yesterday too: streak + 1
  /// - Done today already: un-complete (streak reset to 0)
  /// - Gap of >1 day: streak restarts at 1
  Future<void> toggleHabit(String id) async {
    final current = state.valueOrNull?.firstWhere((h) => h.id == id);
    if (current == null) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    int newStreak;
    DateTime? newLastDone;
    bool justCompleted = false;

    if (current.lastDoneAt != null) {
      final lastDone = DateTime(current.lastDoneAt!.year,
          current.lastDoneAt!.month, current.lastDoneAt!.day);

      if (lastDone == today) {
        // Already completed today -> un-complete
        newStreak = 0;
        newLastDone = null;
      } else if (lastDone == yesterday) {
        // Streak continues
        newStreak = current.streak + 1;
        newLastDone = today;
        justCompleted = true;
      } else {
        // Streak broken -> restart
        newStreak = 1;
        newLastDone = today;
        justCompleted = true;
      }
    } else {
      // First completion
      newStreak = 1;
      newLastDone = today;
      justCompleted = true;
    }

    final updated = current.copyWith(
      streak: newStreak,
      bestStreak: current.bestStreak > newStreak
          ? current.bestStreak
          : newStreak,
      lastDoneAt: newLastDone,
    );

    await _dao.updateHabit(updated.toCompanion());
    await load();

    if (justCompleted) {
      final leveledUp = _ref.read(playerProvider.notifier).addExp(Player.habitExp);
      final newPlayer = _ref.read(playerProvider).value!.player;
      _ref.read(rewardProvider.notifier).evaluate(
              player: newPlayer,
              totalHabitsCompleted: state.valueOrNull
                      .where((h) => h.lastDoneAt != null)
                      .length ??
                  0,
              totalTasksCompleted: 0,
              maxStreak: state.valueOrNull
                      .map((h) => h.streak)
                      .reduce((a, b) => a > b ? a : b) ??
                  0,
              hasAwakenedHabit: state.valueOrNull?.any((h) => h.isAwakened) ??
                  false,
            );
      }
    }
  }

  Future<void> deleteHabit(String id) async {
    await _dao.deleteHabit(id);
    await load();
  }

  Future<void> setActive(String id, bool active) async {
    final habit = state.valueOrNull?.firstWhere((h) => h.id == id);
    if (habit == null) return;
    await _dao.updateHabit(habit.copyWith(isActive: active).toCompanion());
    await load();
  }
}

final habitDaoProvider = Provider<HabitDao>((ref) {
  final db = AppDatabase.instance;
  return HabitDao(db);
});

final habitProvider =
    StateNotifierProvider<HabitNotifier, AsyncValue<List<HabitModel>>>(
  (ref) {
    final dao = ref.watch(habitDaoProvider);
    return HabitNotifier(dao, ref);
  },
);
