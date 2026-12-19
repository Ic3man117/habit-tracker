library system_leveler.widgets.level_up_popup;

import 'package:flutter/material.dart';
import 'package:system_leveler/core/theme/persona.dart';

/// Full-screen dopamine celebration shown when the player levels up.
class LevelUpPopup extends StatelessWidget {
  final int newLevel;
  final VoidCallback onDismiss;

  const LevelUpPopup({
    super.key,
    required this.newLevel,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.extension<PersonaTheme>() ??
        const PersonaTheme.forPersona(Persona.warrior);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: accent.primary, width: 2),
          boxShadow: [
            BoxShadow(
              color: accent.primary.withOpacity(0.5),
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Big "SYSTEM" text with a glow
            Text(
              'SYSTEM',
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
                color: accent.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'LEVEL UP!',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: Theme.of(context).colorScheme.onSurface,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'You have reached Level $newLevel.',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceMuted,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: onDismiss,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                ),
                child: const Text(
                  'CONTINUE',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
