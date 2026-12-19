library system_leveler.providers.note_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/database/daos/note_dao.dart';
import '../models/note.dart';

class NoteNotifier extends StateNotifier<AsyncValue<List<NoteModel>>> {
  final NoteDao _dao;
  NoteNotifier(this._dao) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    final rows = await _dao.getAllNotes();
    state = AsyncValue.data(rows.map(NoteModel.fromTable).toList());
  }

  Future<void> addNote({
    required String title,
    required String content,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final now = DateTime.now();
    final note = NoteModel(
      id: id,
      title: title,
      content: content,
      createdAt: now,
      updatedAt: now,
    );
    await _dao.insertNote(note.toCompanion());
    await load();
  }

  Future<void> updateNote(NoteModel note) async {
    await _dao.updateNote(note.copyWith(updatedAt: DateTime.now()).toCompanion());
    await load();
  }

  Future<void> deleteNote(String id) async {
    await _dao.deleteNote(id);
    await load();
  }

  Future<void> togglePin(String id, bool pinned) async {
    final note = state.valueOrNull?.firstWhere((n) => n.id == id);
    if (note == null) return;
    await _dao.updateNote(note.copyWith(isPinned: pinned).toCompanion());
    await load();
  }
}

final noteDaoProvider = Provider<NoteDao>((ref) {
  final db = AppDatabase.instance;
  return NoteDao(db);
});

final noteProvider =
    StateNotifierProvider<NoteNotifier, AsyncValue<List<NoteModel>>>(
  (ref) {
    final dao = ref.watch(noteDaoProvider);
    return NoteNotifier(dao);
  },
);
