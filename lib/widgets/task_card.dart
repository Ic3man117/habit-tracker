library system_leveler.widgets.task_card;

import 'package:flutter/material.dart';
import 'package:system_leveler/core/theme/persona.dart';
import 'package:system_leveler/models/task.dart';

/// A task card with priority tint and completion toggle.
class TaskCard extends StatelessWidget {
  final TaskModel task;
  final PersonaTheme accent;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.accent,
    required this.onToggle,
    required this.onDelete,
  });

  Color _priorityColor() {
    switch (task.priority) {
      case 3: return const Color(0xFFF44336); // high = red
      case 2: return const Color(0xFFF9A825); // med = amber
      default: return const Color(0xFF4CAF50); // low = green
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final done = task.isCompleted;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: done ? Colors.transparent : accent.outline,
          width: 1.2,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Checkbox(
          value: done,
          onChanged: (v) => onToggle(v ?? false),
          activeColor: accent.success,
          checkColor: Colors.white,
        ),
        title: Text(
          task.title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: done
                ? Theme.of(context).colorScheme.onSurface.withOpacity(0.5)
                : Theme.of(context).colorScheme.onSurface,
            decoration: done ? TextDecoration.lineThrough : TextDecoration.none,
          ),
        ),
        subtitle: task.note != null && task.note!.isNotEmpty
            ? Text(
                task.note!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                ),
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: _priorityColor(),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
              onPressed: onDelete,
              tooltip: 'Delete task',
            ),
          ],
        ),
      ),
    );
  }
}
