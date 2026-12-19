library system_leveler.providers.reward_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/player.dart';
import '../models/reward.dart';

/// Reward state: unlocked badges + pending notifications (dopamine pops).
class RewardState {
  final List<Reward> unlocked;
  final List<String> pending; // reward ids waiting to be shown

  const RewardState({this.unlocked = const [], this.pending = const []});

  RewardState copyWith({List<Reward>? unlocked, List<String>? pending}) {
    return RewardState(
      unlocked: unlocked ?? this.unlocked,
      pending: pending ?? this.pending,
    );
  }
}

class RewardNotifier extends StateNotifier<RewardState> {
  final Ref _ref;
  RewardNotifier(this._ref) : super(const RewardState());

  /// Check all catalog rewards against current player/habit/task state and
  /// unlock newly-earned ones. Returns list of newly unlocked rewards.
  List<Reward> evaluate({
    required Player player,
    required int totalHabitsCompleted,
    required int totalTasksCompleted,
    required int maxStreak,
    required bool hasAwakenedHabit,
  }) {
    final newlyUnlocked = <Reward>[];

    for (final catalog in RewardCatalog.all) {
      if (state.unlocked.any((u) => u.id == catalog.id)) continue;

      bool shouldUnlock = false;

      switch (catalog.id) {
        case 'first_quest':
          shouldUnlock = totalHabitsCompleted >= 1 || totalTasksCompleted >= 1;
          break;
        case 'daily_login':
          shouldUnlock = true; // granted on login
          break;
        case 'week_warrior':
          shouldUnlock = maxStreak >= 7;
          break;
        case 'awakened':
          shouldUnlock = hasAwakenedHabit;
          break;
        case 'level_5':
          shouldUnlock = player.level >= 5;
          break;
        case 'level_10':
          shouldUnlock = player.level >= 10;
          break;
        case 'task_master':
          shouldUnlock = totalTasksCompleted >= 10;
          break;
        case 'night_owl':
          // Granted when a habit is completed late; evaluated by caller.
          shouldUnlock = false;
          break;
      }

      if (shouldUnlock) {
        final unlocked = catalog.copyWith(
          isUnlocked: true,
          unlockedAt: DateTime.now(),
        );
        newlyUnlocked.add(unlocked);
        _awardExp(catalog.expBonus);
        state = state.copyWith(
          unlocked: [...state.unlocked, unlocked],
          pending: [...state.pending, catalog.id],
        );
      }
    }

    return newlyUnlocked;
  }

  void _awardExp(int amount) {
    if (amount <= 0) return;
    _ref.read(playerProvider.notifier).addExp(amount);
  }

  /// Mark a pending reward as shown (remove from pending queue).
  void dismiss(String rewardId) {
    state = state.copyWith(pending: state.pending.where((i) => i != rewardId).toList());
  }

  /// Clear all pending notifications.
  void clearPending() {
    state = state.copyWith(pending: []);
  }
}

final rewardProvider =
    StateNotifierProvider<RewardNotifier, RewardState>((ref) {
  return RewardNotifier(ref);
});
