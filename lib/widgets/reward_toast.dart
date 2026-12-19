library system_leveler.widgets.reward_toast;

import 'package:flutter/material.dart';
import 'package:system_leveler/core/theme/persona.dart';
import 'package:system_leveler/models/reward.dart';

/// Small dopamine toast shown when a badge/reward is unlocked.
class RewardToast extends StatelessWidget {
  final Reward reward;
  final VoidCallback onDismiss;

  const RewardToast({
    super.key,
    required this.reward,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.extension<PersonaTheme>() ??
        const PersonaTheme.forPersona(Persona.warrior);

    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.secondary, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: accent.secondary.withOpacity(0.45),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accent.primaryContainer.withOpacity(0.3),
                shape: BoxShape.circle,
                border: Border.all(color: accent.primary, width: 1.5),
              ),
              child: Center(
                child: Icon(reward.icon, color: accent.primary, size: 26),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        'REWARD UNLOCKED',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: accent.primary,
                          letterSpacing: 1.5,
                        ),
                      ),
                      if (reward.expBonus > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: accent.success.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: accent.success.withOpacity(0.4)),
                          ),
                          child: Text(
                            '+${reward.expBonus} EXP',
                            style: TextStyle(
                              color: accent.success,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reward.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    reward.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceMuted,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              color: theme.colorScheme.onSurfaceMuted.withOpacity(0.6),
              onPressed: onDismiss,
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}
