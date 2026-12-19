library system_leveler.screens.onboarding_screen;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:system_leveler/core/theme/app_theme.dart';
import 'package:system_leveler/core/theme/persona.dart';
import 'package:system_leveler/models/player.dart';
import 'package:system_leveler/providers/player_provider.dart';
import 'package:system_leveler/providers/reward_provider.dart';
import 'package:system_leveler/providers/theme_provider.dart';

/// Onboarding / Login: user chooses their Persona (theme accent) and name.
/// This is the "Awakening" entry point — styled like Solo Leveling's system interface.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _nameController = TextEditingController();
  Persona _selected = Persona.warrior;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.extension<PersonaTheme>() ?? const PersonaTheme.forPersona(Persona.warrior);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF08090C), const Color(0xFF0A0B10)]
                : [const Color(0xFFF5F7FA), const Color(0xFFE9EEF5)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 40),
                  // SYSTEM header
                  Text(
                    'SYSTEM',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: accent.primary,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Initialize your awakening.',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: accent.secondary,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 56),

                  // Persona selection card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: accent.outline, width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Choose your Persona',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: Persona.values.map((p) {
                            final selected = _selected == p;
                            final themeData = PersonaTheme.forPersona(p);
                            return ChoiceChip(
                              label: Text(PersonaTheme.personaLabel(p),
                                  style: const TextStyle(letterSpacing: 1)),
                              selected: selected,
                              selectedColor: themeData.primary,
                              backgroundColor: isDark ? const Color(0xFF0D0F16) : const Color(0xFFF1F3F6),
                              labelStyle: TextStyle(
                                color: selected ? themeData.onPrimary : theme.colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                              onSelected: (_) => setState(() => _selected = p),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Awakener name input
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Awakener Name',
                      hintText: 'e.g. Sung Jinwoo',
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _awaken(ref),
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => _awaken(ref),
                      child: const Text(
                        'BEGIN AWAKENING',
                        style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Offline-first • Your data stays on this device',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _awaken(WidgetRef ref) {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final player = Player(
      id: 'player_1',
      name: name,
      persona: _selected,
    );
    ref.read(playerProvider.notifier).setPlayer(player);
    ref.read(themeProvider.notifier).setPersona(_selected);

    // Daily login bonus: small EXP hit to start the dopamine loop.
    ref.read(playerProvider.notifier).addExp(Player.dailyLoginExp);
    ref.read(rewardProvider.notifier).evaluate(
          player: player,
          totalHabitsCompleted: 0,
          totalTasksCompleted: 0,
          maxStreak: 0,
          hasAwakenedHabit: false,
        );
  }
}
