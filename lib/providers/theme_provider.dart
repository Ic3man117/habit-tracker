library system_leveler.providers.theme_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:system_leveler/core/theme/persona.dart';

/// Persisted theme mode + selected persona.
/// Switching Light/Dark mode MUST preserve the active Persona accent colors.
class ThemeState {
  final bool isDarkMode;
  final Persona persona;

  const ThemeState({this.isDarkMode = false, this.persona = Persona.warrior});

  ThemeState copyWith({bool? isDarkMode, Persona? persona}) {
    return ThemeState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      persona: persona ?? this.persona,
    );
  }
}

class ThemeNotifier extends StateNotifier<ThemeState> {
  ThemeNotifier() : super(const ThemeState());

  void toggleDarkMode() {
    state = state.copyWith(isDarkMode: !state.isDarkMode);
  }

  void setDarkMode(bool value) {
    state = state.copyWith(isDarkMode: value);
  }

  void setPersona(Persona persona) {
    state = state.copyWith(persona: persona);
  }
}

final themeProvider =
    StateNotifierProvider<ThemeNotifier, ThemeState>((ref) => ThemeNotifier());
