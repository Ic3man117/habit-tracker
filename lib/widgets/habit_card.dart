library system_leveler.widgets.habit_card;

import 'package:flutter/material.dart';
import 'package:system_leveler/core/theme/persona.dart';
import 'package:system_leveler/models/habit.dart';

/// A habit / daily quest card with quest-log styling, streak, and 21-day awakening progress.
class HabitCard extends StatelessWidget {
  final HabitModel habit;
  final PersonaTheme accent;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const HabitCard({
    super.key,
    required this.habit,
    required this.accent,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final awakened = habit.isAwakened;
    final done = habit.lastDoneAt != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: awakened ? accent.success : accent.outline,
          width: awakened ? 2 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: (awakened ? accent.success : accent.glow)
                .withOpacity(awakened ? 0.3 : 0.15),
            blurRadius: awakened ? 24 : 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: Container(
          width: 32,
          height: 32,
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
            onChanged: (_) => onToggle(),
            activeColor: accent.success,
            checkColor: Colors.white,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
            side: BorderSide.none,
          ),
        ),
        title: Text(
          habit.name,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: done
                ? Theme.of(context).colorScheme.onSurface.withOpacity(0.5)
                : Theme.of(context).colorScheme.onSurface,
            decoration: done ? TextDecoration.lineThrough : TextDecoration.none,
            letterSpacing: 0.5,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: habit.progress,
                minHeight: 6,
                backgroundColor: accent.outline.withOpacity(0.3),
                valueColor: AlwaysStoppedAnimation(
                  awakened ? accent.success : accent.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _StatChip(
                  label: 'Streak ${habit.streak}',
                  icon: Icons.local_fire_department,
                  color: accent.primary,
                ),
                const SizedBox(width: 8),
                _StatChip(
                  label: 'Best ${habit.bestStreak}',
                  icon: Icons.star,
                  color: accent.secondary,
                ),
                if (awakened) ...[
                  const SizedBox(width: 8),
                  _StatChip(
                    label: 'AWAKENED',
                    icon: Icons.auto_awesome,
                    color: accent.success,
                  ),
                ],
                const Spacer(),
                Text(
                  '${(habit.progress * 100).round()}% / 21 days',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceMuted,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, size: 20),
          color: Theme.of(context).colorScheme.onSurfaceMuted.withOpacity(0.6),
          onPressed: onDelete,
          tooltip: 'Delete quest',
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _StatChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 11,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
