library system_leveler.database.daos.note_dao;

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/notes.dart';

@DriftAccessor(tables: [Notes])
class NoteDao extends DbAccessor<AppDatabase> {
  NoteDao(AppDatabase db) : super(db);

  Future<List<Note>> getAllNotes() => select(notes).get();

  Stream<List<Note>> watchAllNotes() => select(notes).watch();

  Future<List<Note>> getPinnedNotes() =>
      (select(notes)..where((t) => t.isPinned.equals(true))).get();

  Future<int> insertNote(Note note) => into(notes).insert(note);

  Future<int> updateNote(Note note) => update(notes).replace(note);

  Future<int> deleteNote(String id) =>
      (delete(notes)..where((t) => t.id.equals(id))).go();
}
