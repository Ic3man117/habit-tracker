import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DataClassName('Habit')
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 80)();
  IntColumn get streak => integer().withDefault(const Constant(0))();
  IntColumn get targetDays => integer().withDefault(const Constant(21))();
  BoolColumn get completedToday =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('QuestTask')
class QuestTasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  BoolColumn get completed =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('JournalEntry')
class JournalEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  TextColumn get body => text().withLength(min: 0, max: 10000)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('SyncTombstone')
class SyncTombstones extends Table {
  TextColumn get entityType => text()();
  IntColumn get entityId => integer()();
  DateTimeColumn get deletedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {entityType, entityId};
}

@DriftDatabase(tables: [Habits, QuestTasks, JournalEntries, SyncTombstones])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'systemleveler'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.createTable(questTasks);
          await m.createTable(journalEntries);
        }
        if (from < 3) {
          await m.createTable(syncTombstones);
        }
      },
    );
  }

  Future<List<Habit>> getAllHabits() =>
      (select(habits)..orderBy([(row) => OrderingTerm.asc(row.id)])).get();

  Future<Habit> addHabit(String title) {
    return into(habits).insertReturning(HabitsCompanion.insert(title: title));
  }

  Future<void> upsertSyncedHabit({
    required int id,
    required String title,
    required int streak,
    required int targetDays,
    required bool completedToday,
    required DateTime updatedAt,
  }) async {
    await into(habits).insertOnConflictUpdate(
      HabitsCompanion(
        id: Value(id),
        title: Value(title),
        streak: Value(streak),
        targetDays: Value(targetDays),
        completedToday: Value(completedToday),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<void> toggleHabit(Habit habit) {
    final nextStreak = habit.completedToday
        ? (habit.streak - 1).clamp(0, habit.targetDays)
        : (habit.streak + 1).clamp(0, habit.targetDays);

    return (update(habits)..where((row) => row.id.equals(habit.id))).write(
      HabitsCompanion(
        streak: Value(nextStreak),
        completedToday: Value(!habit.completedToday),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<List<QuestTask>> getAllTasks() =>
      (select(questTasks)..orderBy([(row) => OrderingTerm.asc(row.id)])).get();

  Future<QuestTask> addTask(String title) {
    return into(questTasks).insertReturning(
      QuestTasksCompanion.insert(title: title),
    );
  }

  Future<void> upsertSyncedTask({
    required int id,
    required String title,
    required bool completed,
    required DateTime updatedAt,
  }) async {
    await into(questTasks).insertOnConflictUpdate(
      QuestTasksCompanion(
        id: Value(id),
        title: Value(title),
        completed: Value(completed),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<void> toggleTask(QuestTask task) {
    return (update(questTasks)..where((row) => row.id.equals(task.id))).write(
      QuestTasksCompanion(
        completed: Value(!task.completed),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteTask(int id) async {
    final now = DateTime.now();
    await into(syncTombstones).insert(
      SyncTombstonesCompanion.insert(
        entityType: 'tasks',
        entityId: id,
        deletedAt: now,
      ),
      mode: InsertMode.insertOrReplace,
    );
    await (delete(questTasks)..where((row) => row.id.equals(id))).go();
  }

  Future<List<JournalEntry>> getAllJournalEntries() =>
      (select(journalEntries)
            ..orderBy([
              (row) => OrderingTerm.desc(row.updatedAt),
              (row) => OrderingTerm.desc(row.id),
            ]))
          .get();

  Future<JournalEntry> addJournalEntry(String title, String body) {
    return into(journalEntries).insertReturning(
      JournalEntriesCompanion.insert(title: title, body: body),
    );
  }

  Future<void> upsertSyncedJournalEntry({
    required int id,
    required String title,
    required String body,
    required DateTime updatedAt,
  }) async {
    await into(journalEntries).insertOnConflictUpdate(
      JournalEntriesCompanion(
        id: Value(id),
        title: Value(title),
        body: Value(body),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<void> updateJournalEntry(JournalEntry entry, String title, String body) {
    return (update(journalEntries)..where((row) => row.id.equals(entry.id)))
        .write(
          JournalEntriesCompanion(
            title: Value(title),
            body: Value(body),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  Future<void> deleteJournalEntry(int id) async {
    final now = DateTime.now();
    await into(syncTombstones).insert(
      SyncTombstonesCompanion.insert(
        entityType: 'journalEntries',
        entityId: id,
        deletedAt: now,
      ),
      mode: InsertMode.insertOrReplace,
    );
    await (delete(journalEntries)..where((row) => row.id.equals(id))).go();
  }
}
