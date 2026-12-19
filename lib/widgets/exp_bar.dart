library system_leveler.widgets.exp_bar;

import 'package:flutter/material.dart';
import 'package:system_leveler/core/theme/persona.dart';

/// RPG-style EXP progress bar with glowing system accent.
class ExpBar extends StatelessWidget {
  final double progress;
  final PersonaTheme accent;

  const ExpBar({super.key, required this.progress, required this.accent});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: progress.clamp(0.0, 1.0),
        minHeight: 10,
        backgroundColor: accent.outline.withOpacity(0.3),
        valueColor: AlwaysStoppedAnimation(accent.primary),
      ),
    );
  }
}
