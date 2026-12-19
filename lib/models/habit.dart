library system_leveler.models.habit;

import 'package:equatable/equatable.dart';

import '../core/database/tables/habits.dart';

class HabitModel extends Equatable {
  final String id;
  final String name;
  final String? description;
  final bool isActive;
  final int streak;
  final int bestStreak;
  final int expValue;
  final int targetDays; // 21-day awakening target
  final DateTime? createdAt;
  final DateTime? lastDoneAt;
  final String? persona;

  const HabitModel({
    required this.id,
    required this.name,
    this.description,
    this.isActive = true,
    this.streak = 0,
    this.bestStreak = 0,
    this.expValue = 15,
    this.targetDays = 21,
    this.createdAt,
    this.lastDoneAt,
    this.persona,
  });

  factory HabitModel.fromTable(HabitsData data) => HabitModel(
        id: data.id,
        name: data.name,
        description: data.description,
        isActive: data.isActive,
        streak: data.streak,
        bestStreak: data.bestStreak,
        expValue: data.expValue,
        targetDays: data.targetDays,
        createdAt: data.createdAt,
        lastDoneAt: data.lastDoneAt,
        persona: data.persona,
      );

  HabitsCompanion toCompanion() => HabitsCompanion(
        id: Value(id),
        name: Value(name),
        description: Value(description),
        isActive: Value(isActive),
        streak: Value(streak),
        bestStreak: Value(bestStreak),
        expValue: Value(expValue),
        targetDays: Value(targetDays),
        createdAt: createdAt == null ? Value.absent() : Value(createdAt!),
        lastDoneAt: lastDoneAt == null ? Value.absent() : Value(lastDoneAt!),
        persona: persona == null ? Value.absent() : Value(persona!),
      );

  double get progress {
    if (targetDays <= 0) return 1.0;
    return (streak / targetDays).clamp(0.0, 1.0);
  }

  bool get isAwakened => streak >= targetDays;

  HabitModel copyWith({
    String? id,
    String? name,
    String? description,
    bool? isActive,
    int? streak,
    int? bestStreak,
    int? expValue,
    int? targetDays,
    DateTime? createdAt,
    DateTime? lastDoneAt,
    String? persona,
  }) {
    return HabitModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      expValue: expValue ?? this.expValue,
      targetDays: targetDays ?? this.targetDays,
      createdAt: createdAt ?? this.createdAt,
      lastDoneAt: lastDoneAt ?? this.lastDoneAt,
      persona: persona ?? this.persona,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, description, isActive, streak, bestStreak, expValue,
       targetDays, createdAt, lastDoneAt, persona];
}
