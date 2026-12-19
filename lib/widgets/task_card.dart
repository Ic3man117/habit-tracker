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
      case 3: return const Color(0xFFFF4444); // high = red
      case 2: return const Color(0xFFFFB800); // med = amber
      default: return const Color(0xFF00FF88); // low = system green
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final done = task.isCompleted;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: done ? Colors.transparent : accent.outline,
          width: 1.5,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: done ? accent.success : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: done ? accent.success : accent.outline,
              width: 1.5,
            ),
          ),
          child: Checkbox(
            value: done,
            onChanged: (v) => onToggle(v ?? false),
            activeColor: accent.success,
            checkColor: Colors.white,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
            side: BorderSide.none,
          ),
        ),
        title: Text(
          task.title,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: done
                ? Theme.of(context).colorScheme.onSurface.withOpacity(0.5)
                : Theme.of(context).colorScheme.onSurface,
            decoration: done ? TextDecoration.lineThrough : TextDecoration.none,
            letterSpacing: 0.5,
          ),
        ),
        subtitle: task.note != null && task.note!.isNotEmpty
            ? Text(
                task.note!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceMuted,
                  letterSpacing: 0.3,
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
              color: Theme.of(context).colorScheme.onSurfaceMuted.withOpacity(0.6),
              onPressed: onDelete,
              tooltip: 'Delete task',
            ),
          ],
        ),
      ),
    );
  }
}
