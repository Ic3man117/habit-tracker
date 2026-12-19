library system_leveler.models.note;

import 'package:equatable/equatable.dart';

import '../core/database/tables/notes.dart';

class NoteModel extends Equatable {
  final String id;
  final String title;
  final String content;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isPinned;

  const NoteModel({
    required this.id,
    required this.title,
    required this.content,
    this.createdAt,
    this.updatedAt,
    this.isPinned = false,
  });

  factory NoteModel.fromTable(NotesData data) => NoteModel(
        id: data.id,
        title: data.title,
        content: data.content,
        createdAt: data.createdAt,
        updatedAt: data.updatedAt,
        isPinned: data.isPinned,
      );

  NotesCompanion toCompanion() => NotesCompanion(
        id: Value(id),
        title: Value(title),
        content: Value(content),
        createdAt: createdAt == null ? Value.absent() : Value(createdAt!),
        updatedAt: updatedAt == null ? Value.absent() : Value(updatedAt!),
        isPinned: Value(isPinned),
      );

  NoteModel copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isPinned,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, content, createdAt, updatedAt, isPinned];
}
