library system_leveler.providers.task_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/database/daos/task_dao.dart';
import '../models/player.dart';
import '../models/reward.dart';
import '../models/task.dart';

class TaskNotifier extends StateNotifier<AsyncValue<List<TaskModel>>> {
  final TaskDao _dao;
  final Ref _ref;
  TaskNotifier(this._dao, this._ref) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    final rows = await _dao.getAllTasks();
    state = AsyncValue.data(rows.map(TaskModel.fromTable).toList());
  }

  Future<void> addTask({
    required String title,
    String? note,
    int priority = 1,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final task = TaskModel(
      id: id,
      title: title,
      note: note,
      priority: priority,
      expValue: 10,
      createdAt: DateTime.now(),
    );
    await _dao.insertTask(task.toCompanion());
    await load();
  }

  /// Toggle a task's completion. Awards EXP + evaluates rewards when completed.
  Future<void> toggleTask(String id, bool completed) async {
    await _dao.toggleTask(id, completed);
    await load();

    if (completed) {
      final player = _ref.read(playerProvider).player;
      final leveledUp = _ref.read(playerProvider.notifier).addExp(Player.taskExp);
      _ref.read(rewardProvider.notifier).evaluate(
            player: player,
            totalHabitsCompleted: 0,
            totalTasksCompleted: state.valueOrNull
                .where((t) => t.isCompleted)
                .length,
            maxStreak: 0,
            hasAwakenedHabit: false,
          );
    }
  }

  Future<void> deleteTask(String id) async {
    await _dao.deleteTask(id);
    await load();
  }

  Future<void> updateTask(TaskModel task) async {
    await _dao.updateTask(task.toCompanion());
    await load();
  }
}

final taskDaoProvider = Provider<TaskDao>((ref) {
  final db = AppDatabase.instance;
  return TaskDao(db);
});

final taskProvider =
    StateNotifierProvider<TaskNotifier, AsyncValue<List<TaskModel>>>(
  (ref) {
    final dao = ref.watch(taskDaoProvider);
    return TaskNotifier(dao, ref);
  },
);
