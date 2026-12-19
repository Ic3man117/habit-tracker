library system_leveler.widgets.persona_chip;

import 'package:flutter/material.dart';
import 'package:system_leveler/core/theme/persona.dart';

/// Small chip showing the active Persona accent color.
class PersonaChip extends StatelessWidget {
  final Persona persona;
  final double size;

  const PersonaChip({super.key, required this.persona, this.size = 20});

  @override
  Widget build(BuildContext context) {
    final themeData = PersonaTheme.forPersona(persona);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: themeData.primary,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: themeData.primary.withOpacity(0.45),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          personaLabelInitial(persona),
          style: TextStyle(
            color: themeData.onPrimary,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.45,
          ),
        ),
      ),
    );
  }

  static String personaLabelInitial(Persona p) {
    switch (p) {
      case Persona.warrior: return 'W';
      case Persona.mage: return 'M';
      case Persona.rogue: return 'R';
      case Persona.paladin: return 'P';
      case Persona.aesthetic: return 'A';
    }
  }
}
