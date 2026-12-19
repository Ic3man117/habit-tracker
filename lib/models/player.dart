library system_leveler.models.player;

import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

import '../core/theme/persona.dart';

/// The player's RPG profile: level, EXP, stats, and chosen Persona.
class Player extends Equatable {
  final String id;
  final String name;
  final Persona persona;
  final int level;
  final int exp;
  final int expToNext;
  final int totalAwakenings;
  final DateTime createdAt;

  const Player({
    required this.id,
    required this.name,
    required this.persona,
    this.level = 1,
    this.exp = 0,
    this.expToNext = 100,
    this.totalAwakenings = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// EXP rewards for each action (dopamine hooks).
  static const int habitExp = 15;
  static const int taskExp = 10;
  static const int noteExp = 5;
  static const int dailyLoginExp = 10;
  static const int streakBonusExp = 5;

  /// EXP required to reach the given level (formula: 100 * 1.5^(level-1)).
  static int expForLevel(int level) => (100 * (1.5.pow(level - 1))).round();

  Player copyWith({
    String? id,
    String? name,
    Persona? persona,
    int? level,
    int? exp,
    int? expToNext,
    int? totalAwakenings,
    DateTime? createdAt,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      persona: persona ?? this.persona,
      level: level ?? this.level,
      exp: exp ?? this.exp,
      expToNext: expToNext ?? this.expToNext,
      totalAwakenings: totalAwakenings ?? this.totalAwakenings,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Add EXP and handle level-ups. Returns (newPlayer, leveledUp, levelsGained).
  (Player, bool, int) addExp(int amount) {
    int newExp = exp + amount;
    int newLevel = level;
    int levelsGained = 0;

    while (newExp >= expToNext) {
      newExp -= expToNext;
      newLevel += 1;
      levelsGained += 1;
    }

    final newExpToNext = expForLevel(newLevel);
    final newPlayer = copyWith(
      level: newLevel,
      exp: newExp,
      expToNext: newExpToNext,
      totalAwakenings: totalAwakenings + levelsGained,
    );
    return (newPlayer, levelsGained > 0, levelsGained);
  }

  double get expProgress {
    if (expToNext <= 0) return 1.0;
    return (exp / expToNext).clamp(0.0, 1.0);
  }

  String get formattedCreatedAt => DateFormat('MMM d, yyyy').format(createdAt);

  @override
  List<Object?> get props =>
      [id, name, persona, level, exp, expToNext, totalAwakenings, createdAt];
}
