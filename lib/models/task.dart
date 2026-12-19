library system_leveler.models.task;

import 'package:equatable/equatable.dart';

import '../core/database/tables/tasks.dart';

class TaskModel extends Equatable {
  final String id;
  final String title;
  final String? note;
  final bool isCompleted;
  final int priority; // 1 low, 2 med, 3 high
  final int expValue;
  final DateTime? dueDate;
  final DateTime? createdAt;
  final DateTime? completedAt;

  const TaskModel({
    required this.id,
    required this.title,
    this.note,
    this.isCompleted = false,
    this.priority = 1,
    this.expValue = 10,
    this.dueDate,
    this.createdAt,
    this.completedAt,
  });

  factory TaskModel.fromTable(TasksData data) => TaskModel(
        id: data.id,
        title: data.title,
        note: data.note,
        isCompleted: data.isCompleted,
        priority: data.priority,
        expValue: data.expValue,
        dueDate: data.dueDate,
        createdAt: data.createdAt,
        completedAt: data.completedAt,
      );

  TasksCompanion toCompanion() => TasksCompanion(
        id: Value(id),
        title: Value(title),
        note: Value(note),
        isCompleted: Value(isCompleted),
        priority: Value(priority),
        expValue: Value(expValue),
        dueDate: dueDate == null ? Value.absent() : Value(dueDate!),
        createdAt: createdAt == null ? Value.absent() : Value(createdAt!),
        completedAt: completedAt == null ? Value.absent() : Value(completedAt!),
      );

  TaskModel copyWith({
    String? id,
    String? title,
    String? note,
    bool? isCompleted,
    int? priority,
    int? expValue,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      expValue: expValue ?? this.expValue,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, note, isCompleted, priority, expValue, dueDate,
       createdAt, completedAt];
}
