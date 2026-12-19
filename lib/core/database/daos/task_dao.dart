library system_leveler.database.daos.task_dao;

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/tasks.dart';

@DriftAccessor(tables: [Tasks])
class TaskDao extends DbAccessor<AppDatabase> {
  TaskDao(AppDatabase db) : super(db);

  Future<List<Task>> getAllTasks() => select(tasks).get();

  Stream<List<Task>> watchAllTasks() => select(tasks).watch();

  Future<List<Task>> getPendingTasks() =>
      (select(tasks)..where((t) => t.isCompleted.equals(false))).get();

  Future<int> insertTask(Task task) => into(tasks).insert(task);

  Future<int> updateTask(Task task) => update(tasks).replace(task);

  Future<int> deleteTask(String id) =>
      (delete(tasks)..where((t) => t.id.equals(id))).go();

  Future<int> toggleTask(String id, bool completed) =>
      (update(tasks)..where((t) => t.id.equals(id)))
          .write(TasksCompanion(
            isCompleted: Value(completed),
            completedAt: Value(completed ? DateTime.now() : null),
          ));
}
