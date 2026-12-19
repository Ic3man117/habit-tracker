library system_leveler.core.theme.app_theme;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'persona.dart';

/// Builds a Solo Leveling-inspired Material 3 theme.
/// The app is primarily dark (immersive system interface).
/// Switching Light/Dark mode preserves the active Persona accent colors.
class AppTheme {
  static ThemeData darkTheme(Persona persona) {
    final personaTheme = PersonaTheme.forPersona(persona);
    return _buildTheme(personaTheme, Brightness.dark);
  }

  static ThemeData lightTheme(Persona persona) {
    final personaTheme = PersonaTheme.forPersona(persona);
    return _buildTheme(personaTheme, Brightness.light);
  }

  static ThemeData _buildTheme(PersonaTheme personaTheme, Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      // Base color scheme seeded from the Persona primary (preserved across light/dark)
      colorScheme: ColorScheme.fromSeed(
        seedColor: personaTheme.primary,
        brightness: brightness,
        primary: personaTheme.primary,
        onPrimary: personaTheme.onPrimary,
        surface: isDark ? const Color(0xFF0A0B10) : const Color(0xFFF5F7FA),
        onSurface: personaTheme.onSurface,
      ).copyWith(
        surfaceTint: personaTheme.surfaceTint,
        error: personaTheme.error,
        onSurface: personaTheme.onSurface,
      ),
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF08090C)   // near-black system background
          : const Color(0xFFF5F7FA),
      cardColor: isDark
          ? const Color(0xFF111318)   // dark card surface
          : const Color(0xFFFFFFFF),
      dividerTheme: DividerThemeData(
        color: isDark
            ? const Color(0xFF1A1C22)
            : const Color(0xFFE5E7EB),
      ),
      // Typography: digital / system feel
      textTheme: GoogleFonts.orbitronTextTheme(
        ThemeData(brightness: brightness).textTheme,
      ).copyWith(
        bodyLarge: GoogleFonts.poppins(
          color: isDark ? const Color(0xFFE8E8E8) : const Color(0xFF1F2937),
        ),
        bodyMedium: GoogleFonts.poppins(
          color: isDark ? const Color(0xFFB8B8B8) : const Color(0xFF4B5563),
        ),
        bodySmall: GoogleFonts.poppins(
          color: isDark ? const Color(0xFF888888) : const Color(0xFF6B7280),
        ),
        titleLarge: GoogleFonts.orbitron(
          color: personaTheme.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: 2,
        ),
        titleMedium: GoogleFonts.orbitron(
          color: personaTheme.primary,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
        headlineSmall: GoogleFonts.orbitron(
          color: isDark ? const Color(0xFFE8E8E8) : const Color(0xFF1F2937),
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
        displaySmall: GoogleFonts.orbitron(
          color: personaTheme.primary,
          fontWeight: FontWeight.w900,
          letterSpacing: 4,
        ),
      ),
      // Elevated buttons: solid system color with glow
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: personaTheme.primary,
          foregroundColor: personaTheme.onPrimary,
          elevation: 0,
          shadowColor: personaTheme.glow.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: personaTheme.outline, width: 1),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.orbitron(
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            fontSize: 14,
          ),
        ),
      ),
      // Outlined buttons: quest-log style borders
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: personaTheme.primary,
          side: BorderSide(color: personaTheme.outline, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.orbitron(
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            fontSize: 14,
          ),
        ),
      ),
      // Text buttons
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: personaTheme.primary,
          textStyle: GoogleFonts.orbitron(
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
            fontSize: 14,
          ),
        ),
      ),
      // Input fields: dark system terminal style
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? const Color(0xFF0D0F16)
            : const Color(0xFFF1F3F6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: personaTheme.outline, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: personaTheme.outline, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: personaTheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: personaTheme.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: personaTheme.error, width: 2),
        ),
        labelStyle: TextStyle(
          color: isDark ? personaTheme.onSurfaceMuted : const Color(0xFF6B7280),
          fontSize: 14,
        ),
        hintStyle: TextStyle(
          color: isDark ? const Color(0xFF555555) : const Color(0xFF9CA3AF),
          fontSize: 14,
        ),
        prefixIconColor: isDark ? personaTheme.secondary : const Color(0xFF6B7280),
      ),
      // Checkbox theme: system accent
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return personaTheme.primary;
          }
          return Colors.transparent;
        }),
        checkColor: MaterialStateProperty.all(personaTheme.onPrimary),
        side: BorderSide(color: personaTheme.outline, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      // Switch theme
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return personaTheme.primary;
          }
          return personaTheme.outline;
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return personaTheme.primary.withOpacity(0.4);
          }
          return const Color(0xFF2A2C34);
        }),
      ),
      // Dialog theme: quest log popup style
      dialogTheme: DialogTheme(
        backgroundColor: isDark ? const Color(0xFF111318) : const Color(0xFFFFFFFF),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: personaTheme.outline, width: 1.5),
        ),
        titleTextStyle: GoogleFonts.orbitron(
          color: personaTheme.primary,
          fontWeight: FontWeight.w800,
          fontSize: 20,
          letterSpacing: 1.5,
        ),
        contentTextStyle: GoogleFonts.poppins(
          color: isDark ? const Color(0xFFE8E8E8) : const Color(0xFF1F2937),
          fontSize: 14,
        ),
      ),
      // Bottom navigation
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF0A0B10) : const Color(0xFFF5F7FA),
        selectedItemColor: personaTheme.primary,
        unselectedItemColor: personaTheme.onSurfaceMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      // Apply the PersonaTheme extension so accents are accessible everywhere
      extensions: [personaTheme],
    );
  }
}
