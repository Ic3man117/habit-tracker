import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

String habitDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

int calculateHabitStreak(
  Iterable<String> completionDates, {
  required DateTime today,
  int legacyStreak = 0,
  String? legacyStreakThrough,
}) {
  final dates = completionDates.toSet();
  var currentDay = DateTime(today.year, today.month, today.day);
  if (!dates.contains(habitDateKey(currentDay))) {
    currentDay = DateTime(
      currentDay.year,
      currentDay.month,
      currentDay.day - 1,
    );
  }

  var streak = 0;
  while (dates.contains(habitDateKey(currentDay))) {
    streak++;
    currentDay = DateTime(
      currentDay.year,
      currentDay.month,
      currentDay.day - 1,
    );
  }

  if (habitDateKey(currentDay) == legacyStreakThrough) {
    streak += legacyStreak;
  }
  return streak;
}

@DataClassName('Habit')
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 80)();
  IntColumn get streak => integer().withDefault(const Constant(0))();
  IntColumn get legacyStreak => integer().nullable()();
  TextColumn get legacyStreakThrough => text().nullable()();
  IntColumn get targetDays => integer().withDefault(const Constant(21))();
  BoolColumn get completedToday =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('HabitCompletion')
class HabitCompletions extends Table {
  IntColumn get habitId => integer()();
  TextColumn get completedOn => text()();

  @override
  Set<Column<Object>> get primaryKey => {habitId, completedOn};
}

@DataClassName('QuestTask')
class QuestTasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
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

@DriftDatabase(
  tables: [
    Habits,
    HabitCompletions,
    QuestTasks,
    JournalEntries,
    SyncTombstones,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'systemleveler',
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );

  @override
  int get schemaVersion => 4;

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
        if (from < 4) {
          await m.addColumn(habits, habits.legacyStreak);
          await m.addColumn(habits, habits.legacyStreakThrough);
          await m.createTable(habitCompletions);

          final now = DateTime.now();
          final today = habitDateKey(now);
          final yesterday = habitDateKey(
            DateTime(now.year, now.month, now.day - 1),
          );
          final existingHabits = await select(habits).get();
          for (final habit in existingHabits) {
            final updatedOn = habitDateKey(habit.updatedAt);
            final isRecent = updatedOn == today || updatedOn == yesterday;
            final completedToday = habit.completedToday && updatedOn == today;
            final estimatedStreak = isRecent
                ? (habit.streak - (completedToday ? 1 : 0)).clamp(
                    0,
                    habit.targetDays,
                  )
                : 0;

            await (update(
              habits,
            )..where((row) => row.id.equals(habit.id))).write(
              HabitsCompanion(
                streak: Value(
                  (estimatedStreak + (completedToday ? 1 : 0)).clamp(
                    0,
                    habit.targetDays,
                  ),
                ),
                legacyStreak: Value(estimatedStreak),
                legacyStreakThrough: Value(yesterday),
                completedToday: Value(completedToday),
              ),
            );
            if (completedToday) {
              await into(habitCompletions).insert(
                HabitCompletionsCompanion.insert(
                  habitId: habit.id,
                  completedOn: today,
                ),
              );
            }
          }
        }
      },
    );
  }

  Future<List<Habit>> getAllHabits({DateTime? today}) async {
    final currentDate = today ?? DateTime.now();
    final currentDateKey = habitDateKey(currentDate);
    final allHabits = await (select(
      habits,
    )..orderBy([(row) => OrderingTerm.asc(row.id)])).get();

    for (final habit in allHabits) {
      final completionDates = await getHabitCompletionDates(habit.id);
      if (completionDates.isEmpty && habit.legacyStreakThrough == null) {
        continue;
      }

      final completedToday = completionDates.contains(currentDateKey);
      final streak = calculateHabitStreak(
        completionDates,
        today: currentDate,
        legacyStreak: habit.legacyStreak ?? 0,
        legacyStreakThrough: habit.legacyStreakThrough,
      ).clamp(0, habit.targetDays);
      if (habit.completedToday != completedToday || habit.streak != streak) {
        await (update(habits)..where((row) => row.id.equals(habit.id))).write(
          HabitsCompanion(
            completedToday: Value(completedToday),
            streak: Value(streak),
          ),
        );
      }
    }

    return (select(habits)..orderBy([(row) => OrderingTerm.asc(row.id)])).get();
  }

  Future<List<String>> getHabitCompletionDates(int habitId) async {
    return (select(habitCompletions)
          ..where((row) => row.habitId.equals(habitId))
          ..orderBy([(row) => OrderingTerm.asc(row.completedOn)]))
        .map((row) => row.completedOn)
        .get();
  }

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
    required int? legacyStreak,
    required String? legacyStreakThrough,
    required List<String> completionDates,
  }) async {
    await transaction(() async {
      await into(habits).insertOnConflictUpdate(
        HabitsCompanion(
          id: Value(id),
          title: Value(title),
          streak: Value(streak),
          targetDays: Value(targetDays),
          completedToday: Value(completedToday),
          updatedAt: Value(updatedAt),
          legacyStreak: Value(legacyStreak),
          legacyStreakThrough: Value(legacyStreakThrough),
        ),
      );
      await (delete(
        habitCompletions,
      )..where((row) => row.habitId.equals(id))).go();
      for (final date in completionDates) {
        await into(habitCompletions).insert(
          HabitCompletionsCompanion.insert(habitId: id, completedOn: date),
        );
      }
    });
  }

  Future<void> toggleHabit(Habit habit, {DateTime? today}) async {
    final currentDate = today ?? DateTime.now();
    final currentDateKey = habitDateKey(currentDate);
    final existing =
        await (select(habitCompletions)..where(
              (row) =>
                  row.habitId.equals(habit.id) &
                  row.completedOn.equals(currentDateKey),
            ))
            .getSingleOrNull();

    await transaction(() async {
      if (existing == null) {
        await into(habitCompletions).insert(
          HabitCompletionsCompanion.insert(
            habitId: habit.id,
            completedOn: currentDateKey,
          ),
        );
      } else {
        await (delete(habitCompletions)..where(
              (row) =>
                  row.habitId.equals(habit.id) &
                  row.completedOn.equals(currentDateKey),
            ))
            .go();
      }

      final completionDates = await getHabitCompletionDates(habit.id);
      final completedToday = existing == null;
      final streak = calculateHabitStreak(
        completionDates,
        today: currentDate,
        legacyStreak: habit.legacyStreak ?? 0,
        legacyStreakThrough: habit.legacyStreakThrough,
      ).clamp(0, habit.targetDays);
      await (update(habits)..where((row) => row.id.equals(habit.id))).write(
        HabitsCompanion(
          streak: Value(streak),
          completedToday: Value(completedToday),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  Future<List<QuestTask>> getAllTasks() =>
      (select(questTasks)..orderBy([(row) => OrderingTerm.asc(row.id)])).get();

  Future<QuestTask> addTask(String title) {
    return into(questTasks)
        .insertReturning(QuestTasksCompanion.insert(title: title));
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
      (select(journalEntries)..orderBy([
            (row) => OrderingTerm.desc(row.updatedAt),
            (row) => OrderingTerm.desc(row.id),
          ]))
          .get();

  Future<JournalEntry> addJournalEntry(String title, String body) {
    return into(
      journalEntries,
    ).insertReturning(JournalEntriesCompanion.insert(title: title, body: body));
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

  Future<void> updateJournalEntry(
    JournalEntry entry,
    String title,
    String body,
  ) {
    return (update(
      journalEntries,
    )..where((row) => row.id.equals(entry.id))).write(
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
