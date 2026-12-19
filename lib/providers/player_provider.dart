library system_leveler.providers.player_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/player.dart';

/// Player RPG state: level, EXP, persona, awakenings.
class PlayerState {
  final Player player;

  const PlayerState({this.player = const Player(id: 'player_1', name: 'Awakener')});

  PlayerState copyWith({Player? player}) {
    return PlayerState(player: player ?? this.player);
  }
}

class PlayerNotifier extends StateNotifier<PlayerState> {
  PlayerNotifier() : super(const PlayerState());

  /// Add EXP, handle level-ups, return whether a level-up occurred.
  bool addExp(int amount) {
    final (newPlayer, leveledUp, levelsGained) = state.player.addExp(amount);
    state = state.copyWith(player: newPlayer);
    return leveledUp;
  }

  void setName(String name) {
    state = state.copyWith(player: state.player.copyWith(name: name));
  }

  /// Replace the player entirely (used during onboarding awakening).
  void setPlayer(Player player) {
    state = state.copyWith(player: player);
  }

  void setPersona(Object persona) {
    // persona is Persona enum; theme provider also tracks it separately.
  }
}

final playerProvider = StateNotifierProvider<PlayerNotifier, PlayerState>(
  (ref) => PlayerNotifier(),
);
