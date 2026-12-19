library system_leveler.core.theme.persona;

import 'package:flutter/material.dart';

/// A Persona defines an RPG "class" that drives the app's dynamic accent colors.
/// Each Persona maps to a Solo Leveling-inspired system accent palette.
enum Persona {
  warrior,    // deep system blue - the default "System" color
  mage,       // arcane purple
  rogue,      // shadow violet
  paladin,    // holy gold
  aesthetic,  // moonlight cyan
}

/// ThemeExtension holding the dynamic accent token set for a Persona.
/// Light/Dark mode switches MUST preserve the active Persona accent colors.
class PersonaTheme extends ThemeExtension<PersonaTheme> {
  /// Primary system accent color (glowing borders, buttons, highlights).
  final Color primary;
  /// Lighter tint of primary for containers and subtle fills.
  final Color primaryContainer;
  /// Secondary accent for complementary UI elements.
  final Color secondary;
  /// Glow color used for shadows and neon effects.
  final Color glow;
  /// Surface tint for elevated containers.
  final Color surfaceTint;
  /// Error / danger color.
  final Color error;
  /// Success / quest-complete color.
  final Color success;
  /// Text color on primary backgrounds.
  final Color onPrimary;
  /// Primary text color on surfaces.
  final Color onSurface;
  /// Muted text color.
  final Color onSurfaceMuted;
  /// Border / outline color for quest-log cards.
  final Color outline;

  const PersonaTheme({
    required this.primary,
    required this.primaryContainer,
    required this.secondary,
    required this.glow,
    required this.surfaceTint,
    required this.error,
    required this.success,
    required this.onPrimary,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.outline,
  });

  @override
  PersonaTheme copyWith({
    Color? primary,
    Color? primaryContainer,
    Color? secondary,
    Color? glow,
    Color? surfaceTint,
    Color? error,
    Color? success,
    Color? onPrimary,
    Color? onSurface,
    Color? onSurfaceMuted,
    Color? outline,
  }) {
    return PersonaTheme(
      primary: primary ?? this.primary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      secondary: secondary ?? this.secondary,
      glow: glow ?? this.glow,
      surfaceTint: surfaceTint ?? this.surfaceTint,
      error: error ?? this.error,
      success: success ?? this.success,
      onPrimary: onPrimary ?? this.onPrimary,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceMuted: onSurfaceMuted ?? this.onSurfaceMuted,
      outline: outline ?? this.outline,
    );
  }

  @override
  PersonaTheme lerp(ThemeExtension<PersonaTheme>? other, double t) {
    if (other is! PersonaTheme) return this;
    return PersonaTheme(
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      primaryContainer: Color.lerp(primaryContainer, other.primaryContainer, t) ?? primaryContainer,
      secondary: Color.lerp(secondary, other.secondary, t) ?? secondary,
      glow: Color.lerp(glow, other.glow, t) ?? glow,
      surfaceTint: Color.lerp(surfaceTint, other.surfaceTint, t) ?? surfaceTint,
      error: Color.lerp(error, other.error, t) ?? error,
      success: Color.lerp(success, other.success, t) ?? success,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t) ?? onPrimary,
      onSurface: Color.lerp(onSurface, other.onSurface, t) ?? onSurface,
      onSurfaceMuted: Color.lerp(onSurfaceMuted, other.onSurfaceMuted, t) ?? onSurfaceMuted,
      outline: Color.lerp(outline, other.outline, t) ?? outline,
    );
  }

  static PersonaTheme of(BuildContext context) {
    final ext = Theme.of(context).extension<PersonaTheme>();
    return ext ?? PersonaTheme.forPersona(Persona.warrior);
  }

  /// Factory mapping each Persona to its Solo Leveling-inspired accent set.
  factory PersonaTheme.forPersona(Persona persona) {
    switch (persona) {
      case Persona.warrior:
        // The default "System" blue from Solo Leveling
        return const PersonaTheme(
          primary: Color(0xFF00D2FF),      // glowing system blue
          primaryContainer: Color(0xFF003366),
          secondary: Color(0xFF4DA6FF),
          glow: Color(0xFF0066CC),
          surfaceTint: Color(0xFF00D2FF),
          error: Color(0xFFFF4444),
          success: Color(0xFF00FF88),
          onPrimary: Color(0xFF000000),
          onSurface: Color(0xFFE8E8E8),
          onSurfaceMuted: Color(0xFF888888),
          outline: Color(0xFF0066CC),
        );
      case Persona.mage:
        return const PersonaTheme(
          primary: Color(0xFFBB00FF),      // arcane purple
          primaryContainer: Color(0xFF330066),
          secondary: Color(0xFFD26BFF),
          glow: Color(0xFF7B00FF),
          surfaceTint: Color(0xFFBB00FF),
          error: Color(0xFFFF4444),
          success: Color(0xFF00FF88),
          onPrimary: Color(0xFFFFFFFF),
          onSurface: Color(0xFFE8E8E8),
          onSurfaceMuted: Color(0xFF888888),
          outline: Color(0xFF7B00FF),
        );
      case Persona.rogue:
        return const PersonaTheme(
          primary: Color(0xFF6B00FF),      // shadow violet
          primaryContainer: Color(0xFF1A0033),
          secondary: Color(0xFF9A4DFF),
          glow: Color(0xFF4B00FF),
          surfaceTint: Color(0xFF6B00FF),
          error: Color(0xFFFF4444),
          success: Color(0xFF00FF88),
          onPrimary: Color(0xFFFFFFFF),
          onSurface: Color(0xFFE8E8E8),
          onSurfaceMuted: Color(0xFF888888),
          outline: Color(0xFF4B00FF),
        );
      case Persona.paladin:
        return const PersonaTheme(
          primary: Color(0xFFFFD700),      // holy gold
          primaryContainer: Color(0xFF664A00),
          secondary: Color(0xFFFFE06B),
          glow: Color(0xFFB88600),
          surfaceTint: Color(0xFFFFD700),
          error: Color(0xFFFF4444),
          success: Color(0xFF00FF88),
          onPrimary: Color(0xFF000000),
          onSurface: Color(0xFFE8E8E8),
          onSurfaceMuted: Color(0xFF888888),
          outline: Color(0xFFB88600),
        );
      case Persona.aesthetic:
        return const PersonaTheme(
          primary: Color(0xFF00FFFF),      // moonlight cyan
          primaryContainer: Color(0xFF003333),
          secondary: Color(0xFF6BFFFF),
          glow: Color(0xFF00CCCC),
          surfaceTint: Color(0xFF00FFFF),
          error: Color(0xFFFF4444),
          success: Color(0xFF00FF88),
          onPrimary: Color(0xFF000000),
          onSurface: Color(0xFFE8E8E8),
          onSurfaceMuted: Color(0xFF888888),
          outline: Color(0xFF00CCCC),
        );
    }
  }

  String get label => PersonaTheme.personaLabel(this);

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
