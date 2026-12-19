library system_leveler.screens.notes_screen;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:system_leveler/core/theme/app_theme.dart';
import 'package:system_leveler/core/theme/persona.dart';
import 'package:system_leveler/models/note.dart';
import 'package:system_leveler/models/player.dart';
import 'package:system_leveler/providers/note_provider.dart';
import 'package:system_leveler/providers/player_provider.dart';
import 'package:system_leveler/providers/reward_provider.dart';
import 'package:system_leveler/providers/theme_provider.dart';

/// Daily journal / note-taking module. Local CRUD via drift.
class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeProvider);
    final notesAsync = ref.watch(noteProvider);
    final accent = Theme.of(context).extension<PersonaTheme>() ??
        const PersonaTheme.forPersona(Persona.warrior);
    final notes = notesAsync.valueOrNull ?? [];

    final pinned = notes.where((n) => n.isPinned).toList();
    final unpinned = notes.where((n) => !n.isPinned).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SYSTEM LOG'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(themeState.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => ref.read(themeProvider.notifier).toggleDarkMode(),
            tooltip: 'Toggle Light/Dark',
          ),
        ],
      ),
      body: Column(
        children: [
          // Quick note entry
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      hintText: 'Log entry title',
                      prefixIcon: const Icon(Icons.edit_note),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => _showAddNoteDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Log'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: notes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.note_outlined,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(
                          'No log entries yet.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: pinned.length + unpinned.length,
                    itemBuilder: (context, i) {
                      final note = i < pinned.length ? pinned[i] : unpinned[i];
                      return _NoteTile(
                        note: note,
                        accent: accent,
                        onTap: () => _showEditNoteDialog(context, note),
                        onTogglePin: (p) =>
                            ref.read(noteProvider.notifier).togglePin(note.id, p),
                        onDelete: () =>
                            ref.read(noteProvider.notifier).deleteNote(note.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddNoteDialog(context),
        child: const Icon(Icons.add),
        tooltip: 'New log entry',
      ),
    );
  }

  void _showAddNoteDialog(BuildContext context) {
    _titleController.clear();
    _contentController.clear();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New Log Entry'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: 'Title'),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(hintText: 'What happened today?'),
              maxLines: 4,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final title = _titleController.text.trim();
              final content = _contentController.text.trim();
              if (title.isEmpty && content.isEmpty) return;
              ref.read(noteProvider.notifier).addNote(
                    title: title.isEmpty ? '(Untitled)' : title,
                    content: content,
                  );
              // Award small EXP for journaling
              ref.read(playerProvider.notifier).addExp(Player.noteExp);
              ref.read(rewardProvider.notifier).evaluate(
                    player: ref.read(playerProvider).value!.player,
                    totalHabitsCompleted: 0,
                    totalTasksCompleted: 0,
                    maxStreak: 0,
                    hasAwakenedHabit: false,
                  );
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showEditNoteDialog(BuildContext context, NoteModel note) {
    _titleController.text = note.title;
    _contentController.text = note.content;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Log Entry'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: 'Title'),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(hintText: 'Content'),
              maxLines: 4,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final updated = note.copyWith(
                title: _titleController.text.trim(),
                content: _contentController.text.trim(),
                updatedAt: DateTime.now(),
              );
              ref.read(noteProvider.notifier).updateNote(updated);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

/// A single log entry tile.
class _NoteTile extends StatelessWidget {
  final NoteModel note;
  final PersonaTheme accent;
  final VoidCallback onTap;
  final ValueChanged<bool> onTogglePin;
  final VoidCallback onDelete;

  const _NoteTile({
    required this.note,
    required this.accent,
    required this.onTap,
    required this.onTogglePin,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final done = note.isPinned;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.outline, width: 1.2),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: done ? accent.primary : accent.outline.withOpacity(0.2),
          child: Icon(done ? Icons.push_pin : Icons.note,
              color: done ? accent.onPrimary : accent.primary, size: 20),
        ),
        title: Text(
          note.title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              note.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.65),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM d, HH:mm').format(note.updatedAt ?? note.createdAt ?? DateTime.now()),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(done ? Icons.push_pin : Icons.push_pin_outlined,
                  color: done ? accent.primary : Colors.grey),
              onPressed: () => onTogglePin(!done),
              tooltip: done ? 'Unpin' : 'Pin',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
              onPressed: onDelete,
              tooltip: 'Delete',
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
