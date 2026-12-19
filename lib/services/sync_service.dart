import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../database/app_database.dart';

T? _findById<T>(
  Iterable<T> items,
  int id,
  int Function(T item) getId,
) {
  for (final item in items) {
    if (getId(item) == id) return item;
  }
  return null;
}

class SyncService {
  SyncService(this.database);

  final AppDatabase database;

  bool get isAvailable =>
      Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null;

  CollectionReference<Map<String, dynamic>> _collection(
    String uid,
    String name,
  ) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection(name);
  }

  Future<void> synchronize() async {
    if (!isAvailable) return;
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await _syncHabits(uid);
    await _syncTasks(uid);
    await _syncJournalEntries(uid);
  }

  Future<void> _syncHabits(String uid) async {
    final collection = _collection(uid, 'habits');
    final localItems = await database.getAllHabits();
    for (final habit in localItems) {
      await collection.doc(habit.id.toString()).set({
        'title': habit.title,
        'streak': habit.streak,
        'targetDays': habit.targetDays,
        'completedToday': habit.completedToday,
        'legacyStreak': habit.legacyStreak,
        'legacyStreakThrough': habit.legacyStreakThrough,
        'completionDates': await database.getHabitCompletionDates(habit.id),
        'updatedAt': habit.updatedAt.millisecondsSinceEpoch,
      }, SetOptions(merge: true));
    }

    final remote = await collection.get();
    for (final document in remote.docs) {
      final id = int.tryParse(document.id);
      if (id == null) continue;
      final data = document.data();
      final remoteUpdated = DateTime.fromMillisecondsSinceEpoch(
        (data['updatedAt'] as num?)?.toInt() ?? 0,
      );
      final local = _findById(localItems, id, (habit) => habit.id);
      if (local == null || remoteUpdated.isAfter(local.updatedAt)) {
        await database.upsertSyncedHabit(
          id: id,
          title: (data['title'] as String?) ?? 'Untitled quest',
          streak: (data['streak'] as num?)?.toInt() ?? 0,
          targetDays: (data['targetDays'] as num?)?.toInt() ?? 21,
          completedToday: (data['completedToday'] as bool?) ?? false,
          updatedAt: remoteUpdated,
          legacyStreak: (data['legacyStreak'] as num?)?.toInt(),
          legacyStreakThrough: data['legacyStreakThrough'] as String?,
          completionDates:
              (data['completionDates'] as List<dynamic>?)
                  ?.whereType<String>()
                  .toList() ??
              const [],
        );
      }
    }
  }

  Future<void> _syncTasks(String uid) async {
    final collection = _collection(uid, 'tasks');
    final localItems = await database.getAllTasks();
    for (final task in localItems) {
      await collection.doc(task.id.toString()).set({
        'title': task.title,
        'completed': task.completed,
        'updatedAt': task.updatedAt.millisecondsSinceEpoch,
      }, SetOptions(merge: true));
    }

    final tombstoneCollection = _collection(uid, 'tombstones');
    final tombstones = await database
        .customSelect(
          'SELECT entityType, entityId, deletedAt FROM sync_tombstones',
        )
        .get();
    for (final row in tombstones) {
      final entityType = row.read<String>('entityType');
      final entityId = row.read<int>('entityId');
      if (entityType != 'tasks') continue;
      await collection.doc(entityId.toString()).delete();
      await tombstoneCollection.doc('tasks-$entityId').set({
        'entityType': entityType,
        'entityId': entityId,
        'deletedAt': row.read<DateTime>('deletedAt').millisecondsSinceEpoch,
      });
    }

    final remote = await collection.get();
    for (final document in remote.docs) {
      final id = int.tryParse(document.id);
      if (id == null) continue;
      final data = document.data();
      final remoteUpdated = DateTime.fromMillisecondsSinceEpoch(
        (data['updatedAt'] as num?)?.toInt() ?? 0,
      );
      final local = _findById(localItems, id, (task) => task.id);
      if (local == null || remoteUpdated.isAfter(local.updatedAt)) {
        await database.upsertSyncedTask(
          id: id,
          title: (data['title'] as String?) ?? 'Untitled task',
          completed: (data['completed'] as bool?) ?? false,
          updatedAt: remoteUpdated,
        );
      }
    }
  }

  Future<void> _syncJournalEntries(String uid) async {
    final collection = _collection(uid, 'journalEntries');
    final localItems = await database.getAllJournalEntries();
    for (final entry in localItems) {
      await collection.doc(entry.id.toString()).set({
        'title': entry.title,
        'body': entry.body,
        'updatedAt': entry.updatedAt.millisecondsSinceEpoch,
      }, SetOptions(merge: true));
    }

    final tombstoneCollection = _collection(uid, 'tombstones');
    final tombstones = await database
        .customSelect(
          'SELECT entityType, entityId, deletedAt FROM sync_tombstones',
        )
        .get();
    for (final row in tombstones) {
      final entityType = row.read<String>('entityType');
      final entityId = row.read<int>('entityId');
      if (entityType != 'journalEntries') continue;
      await collection.doc(entityId.toString()).delete();
      await tombstoneCollection.doc('journalEntries-$entityId').set({
        'entityType': entityType,
        'entityId': entityId,
        'deletedAt': row.read<DateTime>('deletedAt').millisecondsSinceEpoch,
      });
    }

    final remote = await collection.get();
    for (final document in remote.docs) {
      final id = int.tryParse(document.id);
      if (id == null) continue;
      final data = document.data();
      final remoteUpdated = DateTime.fromMillisecondsSinceEpoch(
        (data['updatedAt'] as num?)?.toInt() ?? 0,
      );
      final local = _findById(localItems, id, (entry) => entry.id);
      if (local == null || remoteUpdated.isAfter(local.updatedAt)) {
        await database.upsertSyncedJournalEntry(
          id: id,
          title: (data['title'] as String?) ?? 'Untitled entry',
          body: (data['body'] as String?) ?? '',
          updatedAt: remoteUpdated,
        );
      }
    }
  }
}
