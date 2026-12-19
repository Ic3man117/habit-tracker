library system_leveler.models.reward;

import 'package:equatable/equatable.dart';

/// A badge / achievement that grants a dopamine hit when unlocked.
class Reward extends Equatable {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int expBonus;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final RewardCategory category;

  const Reward({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.expBonus = 0,
    this.isUnlocked = false,
    this.unlockedAt,
    this.category = RewardCategory.habit,
  });

  Reward copyWith({
    String? id,
    String? title,
    String? description,
    String? icon,
    int? expBonus,
    bool? isUnlocked,
    DateTime? unlockedAt,
    RewardCategory? category,
  }) {
    return Reward(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      expBonus: expBonus ?? this.expBonus,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      category: category ?? this.category,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, description, icon, expBonus, isUnlocked, unlockedAt, category];
}

enum RewardCategory {
  habit,
  task,
  streak,
  level,
  login,
}

/// Preset reward definitions with dopamine-friendly copy.
class RewardCatalog {
  static const List<Reward> all = [
    Reward(
      id: 'first_quest',
      title: 'First Quest',
      description: 'Complete your first daily quest.',
      icon: Icons.task_alt,
      expBonus: 10,
      category: RewardCategory.habit,
    ),
    Reward(
      id: 'week_warrior',
      title: 'Week Warrior',
      description: 'Maintain a 7-day streak on any habit.',
      icon: Icons.local_fire_department,
      expBonus: 50,
      category: RewardCategory.streak,
    ),
    Reward(
      id: 'awakened',
      title: 'Awakened',
      description: 'Reach the 21-Day Awakening on a habit.',
      icon: Icons.auto_awesome,
      expBonus: 100,
      category: RewardCategory.habit,
    ),
    Reward(
      id: 'level_5',
      title: 'Level 5',
      description: 'Reach level 5.',
      icon: Icons.star,
      expBonus: 75,
      category: RewardCategory.level,
    ),
    Reward(
      id: 'level_10',
      title: 'Level 10',
      description: 'Reach level 10.',
      icon: Icons.star,
      expBonus: 150,
      category: RewardCategory.level,
    ),
    Reward(
      id: 'daily_login',
      title: 'Daily Login',
      description: 'Open the app and log in for the day.',
      icon: Icons.login,
      expBonus: 10,
      category: RewardCategory.login,
    ),
    Reward(
      id: 'task_master',
      title: 'Task Master',
      description: 'Complete 10 tasks.',
      icon: Icons.checklist,
      expBonus: 40,
      category: RewardCategory.task,
    ),
    Reward(
      id: 'night_owl',
      title: 'Night Owl',
      description: 'Complete a quest after 8 PM.',
      icon: Icons.nightlight_round,
      expBonus: 20,
      category: RewardCategory.habit,
    ),
  ];

  static Reward byId(String id) =>
      all.firstWhere((r) => r.id == id, orElse: () => all.first);
}
