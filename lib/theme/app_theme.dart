import 'package:material_ui/material_ui.dart';

enum Persona {
  warrior('Warrior', Color(0xFF9C7CFF)),
  aesthetic('Aesthetic', Color(0xFFFF78A8));

  const Persona(this.label, this.accent);

  final String label;
  final Color accent;
}

@immutable
class SystemThemeExtension extends ThemeExtension<SystemThemeExtension> {
  const SystemThemeExtension({required this.accent, required this.accentSoft});

  final Color accent;
  final Color accentSoft;

  @override
  SystemThemeExtension copyWith({Color? accent, Color? accentSoft}) {
    return SystemThemeExtension(
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
    );
  }

  @override
  SystemThemeExtension lerp(
    covariant ThemeExtension<SystemThemeExtension>? other,
    double t,
  ) {
    if (other is! SystemThemeExtension) return this;
    return SystemThemeExtension(
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
    );
  }
}

ThemeData buildAppTheme({required ThemeMode mode, required Persona persona}) {
  final isDark = mode == ThemeMode.dark;
  final seed = persona.accent;
  final scheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: isDark ? Brightness.dark : Brightness.light,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: isDark ? Brightness.dark : Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: isDark
        ? const Color(0xFF090B12)
        : const Color(0xFFF5F3F8),
    extensions: [
      SystemThemeExtension(
        accent: seed,
        accentSoft: seed.withValues(alpha: isDark ? 0.18 : 0.12),
      ),
    ],
  );
}
