library system_leveler.core.theme.app_theme;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'persona.dart';

/// Builds a Material 3 theme for the given brightness and Persona.
/// Switching brightness preserves the active Persona accent colors via ThemeExtension.
class AppTheme {
  static ThemeData lightTheme(Persona persona) {
    final personaTheme = PersonaTheme.forPersona(persona);
    final base = ColorScheme.fromSeed(
      seedColor: personaTheme.primary,
      brightness: Brightness.light,
    );
    return _buildTheme(base, personaTheme, Brightness.light);
  }

  static ThemeData darkTheme(Persona persona) {
    final personaTheme = PersonaTheme.forPersona(persona);
    final base = ColorScheme.fromSeed(
      seedColor: personaTheme.primary,
      brightness: Brightness.dark,
    );
    return _buildTheme(base, personaTheme, Brightness.dark);
  }

  static ThemeData _buildTheme(
    ColorScheme colorScheme,
    PersonaTheme personaTheme,
    Brightness brightness,
  ) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme.copyWith(
        surfaceTint: personaTheme.surfaceTint,
        error: personaTheme.error,
      ),
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xFFF5F7FA)
          : const Color(0xFF0E1116),
      cardColor: brightness == Brightness.light
          ? const Color(0xFFFFFFFF)
          : const Color(0xFF171A21),
      dividerTheme: DividerThemeData(
        color: brightness == Brightness.light
            ? const Color(0xFFE5E7EB)
            : const Color(0xFF2A2F38),
      ),
      textTheme: GoogleFonts.poppinsTextTheme(),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: personaTheme.primary,
          foregroundColor: personaTheme.onPrimary,
          elevation: 2,
          shadowColor: personaTheme.primary.withOpacity(0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: personaTheme.primary,
          side: BorderSide(color: personaTheme.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.light
            ? const Color(0xFFF1F3F6)
            : const Color(0xFF141820),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: personaTheme.outline, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: personaTheme.outline, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: personaTheme.primary, width: 2),
        ),
      ),
      extensions: [personaTheme],
    );
  }
}
