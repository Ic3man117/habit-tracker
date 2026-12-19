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
/// This is the "Awakening" entry point.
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

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark(context)
                ? [const Color(0xFF0E1116), const Color(0xFF171A21)]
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
                  Text(
                    'SYSTEM',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: accent.primary,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Initialize your awakening.',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 48),

                  // Persona selection
                  Text(
                    'Choose your Persona',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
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
                        label: Text(PersonaTheme.personaLabel(p)),
                        selected: selected,
                        selectedColor: themeData.primary,
                        labelStyle: TextStyle(
                          color: selected ? themeData.onPrimary : theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => setState(() => _selected = p),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),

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
                        style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Offline-first • Your data stays on this device',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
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

  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
}
