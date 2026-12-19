library system_leveler.database.daos.habit_dao;

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/habits.dart';

@DriftAccessor(tables: [Habits, HabitEntry])
class HabitDao extends DbAccessor<AppDatabase> {
  HabitDao(AppDatabase db) : super(db);

  Future<List<Habit>> getAllHabits() => select(habits).get();

  Future<List<Habit>> getActiveHabits() =>
      (select(habits)..where((t) => t.isActive.equals(true))).get();

  Stream<List<Habit>> watchAllHabits() => select(habits).watch();

  Future<int> insertHabit(Habit habit) => into(habits).insert(habit);

  Future<int> updateHabit(Habit habit) => update(habits).replace(habit);

  Future<int> deleteHabit(String id) =>
      (delete(habits)..where((t) => t.id.equals(id))).go();

  // Entries
  Future<List<HabitEntryData>> getEntriesForHabit(String habitId) =>
      (select(habitEntry)..where((t) => t.habitId.equals(habitId))).get();

  Future<int> insertEntry(HabitEntryCompanion entry) =>
      into(habitEntry).insert(entry);

  Future<int> markEntryCompleted(String id, bool completed) =>
      (update(habitEntry)
            ..where((t) => t.id.equals(id)))
          .write(HabitEntryCompanion(completed: Value(completed)));

  Stream<List<HabitEntryData>> watchEntries() => select(habitEntry).watch();
}
