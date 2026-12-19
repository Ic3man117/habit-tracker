library system_leveler.database.tables.habits;

import 'package:drift/drift.dart';

class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get description => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get streak => integer().withDefault(const Constant(0))();
  IntColumn get bestStreak => integer().withDefault(const Constant(0))();
  IntColumn get expValue => integer().withDefault(const Constant(10))();
  IntColumn get targetDays => integer().withDefault(const Constant(21))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get lastDoneAt => dateTime().nullable()();

  // Persona assigned to this habit (theme accent)
  TextColumn get persona => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Index> get indexes => [
        Index(isActive),
        Index(persona),
      ];
}

class HabitEntry extends Table {
  TextColumn get id => text()();
  TextColumn get habitId => text().references(Habits, #id)();
  DateTimeColumn get date => dateTime()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  IntColumn get expAwarded => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
