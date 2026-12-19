library system_leveler.core.theme.persona;

import 'package:flutter/material.dart';

/// A Persona defines an RPG "class" that drives the app's dynamic accent colors.
enum Persona {
  warrior,
  mage,
  rogue,
  paladin,
  aesthetic,
}

/// ThemeExtension holding the dynamic accent token set for a Persona.
/// Light/Dark mode switches must preserve the active Persona accent colors.
class PersonaTheme extends ThemeExtension<PersonaTheme> {
  final Color primary;
  final Color primaryContainer;
  final Color secondary;
  final Color surfaceTint;
  final Color error;
  final Color success;
  final Color onPrimary;
  final Color onSurface;
  final Color outline;

  const PersonaTheme({
    required this.primary,
    required this.primaryContainer,
    required this.secondary,
    required this.surfaceTint,
    required this.error,
    required this.success,
    required this.onPrimary,
    required this.onSurface,
    required this.outline,
  });

  @override
  PersonaTheme copyWith({
    Color? primary,
    Color? primaryContainer,
    Color? secondary,
    Color? surfaceTint,
    Color? error,
    Color? success,
    Color? onPrimary,
    Color? onSurface,
    Color? outline,
  }) {
    return PersonaTheme(
      primary: primary ?? this.primary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      secondary: secondary ?? this.secondary,
      surfaceTint: surfaceTint ?? this.surfaceTint,
      error: error ?? this.error,
      success: success ?? this.success,
      onPrimary: onPrimary ?? this.onPrimary,
      onSurface: onSurface ?? this.onSurface,
      outline: outline ?? this.outline,
    );
  }

  @override
  PersonaTheme lerp(ThemeExtension<PersonaTheme>? other, double t) {
    if (other is! PersonaTheme) return this;
    return PersonaTheme(
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      primaryContainer: Color.lerp(primaryContainer, other.primaryContainer, t) ??
          primaryContainer,
      secondary: Color.lerp(secondary, other.secondary, t) ?? secondary,
      surfaceTint: Color.lerp(surfaceTint, other.surfaceTint, t) ?? surfaceTint,
      error: Color.lerp(error, other.error, t) ?? error,
      success: Color.lerp(success, other.success, t) ?? success,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t) ?? onPrimary,
      onSurface: Color.lerp(onSurface, other.onSurface, t) ?? onSurface,
      outline: Color.lerp(outline, other.outline, t) ?? outline,
    );
  }

  static PersonaTheme of(BuildContext context) {
    final ext = Theme.of(context).extension<PersonaTheme>();
    return ext ?? PersonaTheme.forPersona(Persona.warrior);
  }

  /// Factory mapping each Persona to its accent color set.
  factory PersonaTheme.forPersona(Persona persona) {
    switch (persona) {
      case Persona.warrior:
        return const PersonaTheme(
          primary: Color(0xFF6A1B9A),      // dark purple
          primaryContainer: Color(0xFFE1BEE7),
          secondary: Color(0xFF8E24AA),
          surfaceTint: Color(0xFF6A1B9A),
          error: Color(0xFFF44336),
          success: Color(0xFF4CAF50),
          onPrimary: Color(0xFFFFFFFF),
          onSurface: Color(0xFF212121),
          outline: Color(0xFF9C27B0),
        );
      case Persona.mage:
        return const PersonaTheme(
          primary: Color(0xFF303F9F),      // deep indigo
          primaryContainer: Color(0xFFC5CAE9),
          secondary: Color(0xFF5C6BC0),
          surfaceTint: Color(0xFF303F9F),
          error: Color(0xFFF44336),
          success: Color(0xFF4CAF50),
          onPrimary: Color(0xFFFFFFFF),
          onSurface: Color(0xFF212121),
          outline: Color(0xFF3F51B5),
        );
      case Persona.rogue:
        return const PersonaTheme(
          primary: Color(0xFFBF360C),      // dark orange
          primaryContainer: Color(0xFFFFCCBC),
          secondary: Color(0xFFE65100),
          surfaceTint: Color(0xFFBF360C),
          error: Color(0xFFF44336),
          success: Color(0xFF4CAF50),
          onPrimary: Color(0xFFFFFFFF),
          onSurface: Color(0xFF212121),
          outline: Color(0xFFD84315),
        );
      case Persona.paladin:
        return const PersonaTheme(
          primary: Color(0xFF1565C0),      // deep blue
          primaryContainer: Color(0xFFBBDEFB),
          secondary: Color(0xFF42A5F5),
          surfaceTint: Color(0xFF1565C0),
          error: Color(0xFFF44336),
          success: Color(0xFF4CAF50),
          onPrimary: Color(0xFFFFFFFF),
          onSurface: Color(0xFF212121),
          outline: Color(0xFF1976D2),
        );
      case Persona.aesthetic:
        return const PersonaTheme(
          primary: Color(0xFFAD1457),      // pink
          primaryContainer: Color(0xFFF8BBD0),
          secondary: Color(0xFFEC407A),
          surfaceTint: Color(0xFFAD1457),
          error: Color(0xFFF44336),
          success: Color(0xFF4CAF50),
          onPrimary: Color(0xFFFFFFFF),
          onSurface: Color(0xFF212121),
          outline: Color(0xFFC2185B),
        );
    }
  }

  String get label {
    switch (this.runtimeType) {
      default:
        return personaLabel;
    }
  }

  static String personaLabel(Persona p) {
    switch (p) {
      case Persona.warrior: return 'Warrior';
      case Persona.mage: return 'Mage';
      case Persona.rogue: return 'Rogue';
      case Persona.paladin: return 'Paladin';
      case Persona.aesthetic: return 'Aesthetic';
    }
  }
}
