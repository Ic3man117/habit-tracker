import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:systemleveler/database/app_database.dart';
import 'package:systemleveler/main.dart';
import 'package:systemleveler/providers/app_providers.dart';
import 'package:systemleveler/theme/app_theme.dart';

void main() {
  testWidgets('Dashboard renders and persona toggles', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitsProvider.overrideWith((ref) async => <Habit>[]),
          tasksProvider.overrideWith((ref) async => <QuestTask>[]),
          journalEntriesProvider.overrideWith(
            (ref) async => <JournalEntry>[],
          ),
          onboardingCompleteProvider.overrideWith(
            () => OnboardingNotifier(true),
          ),
        ],
        child: const SystemLevelerApp(),
      ),
    );
    await tester.pump();

    expect(find.text('SYSTEM // DAILY QUESTS'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pump();

    expect(find.byIcon(Icons.person_outline), findsOneWidget);

    await tester.tap(find.text('Tasks'));
    await tester.pump();
    expect(find.text('No tasks yet. Create one for today\'s mission.'), findsOneWidget);

    await tester.tap(find.text('Journal'));
    await tester.pump();
    expect(
      find.text('No journal entries yet. Record a daily reflection.'),
      findsOneWidget,
    );
  });

  test('Light and dark themes preserve persona accent', () {
    const persona = Persona.warrior;
    final light = buildAppTheme(mode: ThemeMode.light, persona: persona);
    final dark = buildAppTheme(mode: ThemeMode.dark, persona: persona);

    expect(light.extension<SystemThemeExtension>()!.accent, persona.accent);
    expect(dark.extension<SystemThemeExtension>()!.accent, persona.accent);
  });
}
