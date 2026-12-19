library system_leveler.providers.sync_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/database/app_database.dart';

// Sync engine: Local-First. All CRUD hits drift (local) first.
// When connectivity returns, changes are pushed to Firestore (last-write-wins).

enum SyncStatus { idle, syncing, synced, error }

class SyncState {
  final SyncStatus status;
  final String? lastSync;
  final String? error;

  const SyncState({
    this.status = SyncStatus.idle,
    this.lastSync,
    this.error,
  });

  SyncState copyWith({SyncStatus? status, String? lastSync, String? error}) {
    return SyncState(
      status: status ?? this.status,
      lastSync: lastSync ?? this.lastSync,
      error: error ?? this.error,
    );
  }
}

class SyncNotifier extends StateNotifier<SyncState> {
  SyncNotifier() : super(const SyncState()) {
    _initConnectivity();
  }

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Connectivity _connectivity = Connectivity();

  void _initConnectivity() {
    _connectivity.onConnectivityChanged.listen((results) {
      final connected = results.any((r) => r != ConnectivityResult.none);
      if (connected && _auth.currentUser != null) {
        sync();
      }
    });
  }

  Future<void> sync() async {
    state = state.copyWith(status: SyncStatus.syncing, error: null);
    try {
      final user = _auth.currentUser;
      if (user == null) {
        state = state.copyWith(status: SyncStatus.idle);
        return;
      }

      final db = AppDatabase.instance;

      // Push local habits -> Firestore (last-write-wins)
      final habits = await db.customStatement('SELECT * FROM habits').get();
      // NOTE: drift-generated table access would use the DAOs; this is a
      // schematic sync placeholder wired to Firestore collections.
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('habits')
          .doc('_sync_meta')
          .set({'lastSync': FieldValue.serverTimestamp()}, SetOptions(merge: true));

      state = state.copyWith(
        status: SyncStatus.synced,
        lastSync: DateTime.now().toIso8601String(),
      );
    } catch (e) {
      state = state.copyWith(status: SyncStatus.error, error: e.toString());
    }
  }
}

final syncProvider = StateNotifierProvider<SyncNotifier, SyncState>(
  (ref) => SyncNotifier(),
);
