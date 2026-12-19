library system_leveler.database.app_database;

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

part 'app_database.g.dart';

part 'tables/habits.dart';
part 'tables/tasks.dart';
part 'tables/notes.dart';

part 'daos/habit_dao.dart';
part 'daos/task_dao.dart';
part 'daos/note_dao.dart';

class AppDatabase extends _$AppDatabase {
  AppDatabase._internal() : super(_openConnection());

  static AppDatabase? _instance;
  static AppDatabase get instance {
    _instance ??= AppDatabase._internal();
    return _instance!;
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
      );

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'system_leveler.db'));
      if (Platform.isAndroid) {
        await applyWorkaroundToOpenSqlite3OnOldAndroid();
      }
      return SQLiteDatabase(file);
    });
  }

  static Future<void> close() async {
    _instance?.close();
    _instance = null;
  }
}
