import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:systemleveler/database/app_database.dart';

void main() {
  group('calculateHabitStreak', () {
    test('counts consecutive completions through today', () {
      expect(
        calculateHabitStreak([
          '2026-12-17',
          '2026-12-18',
          '2026-12-19',
        ], today: DateTime(2026, 12, 19)),
        3,
      );
    });

    test('keeps yesterday’s streak while today is still incomplete', () {
      expect(
        calculateHabitStreak([
          '2026-12-17',
          '2026-12-18',
        ], today: DateTime(2026, 12, 19)),
        2,
      );
    });

    test('breaks the streak when yesterday was missed', () {
      expect(
        calculateHabitStreak([
          '2026-12-16',
          '2026-12-17',
          '2026-12-19',
        ], today: DateTime(2026, 12, 19)),
        1,
      );
    });

    test('adds the preserved estimate only when dates connect to it', () {
      expect(
        calculateHabitStreak(
          ['2026-12-19'],
          today: DateTime(2026, 12, 19),
          legacyStreak: 4,
          legacyStreakThrough: '2026-12-18',
        ),
        5,
      );
      expect(
        calculateHabitStreak(
          ['2026-12-19'],
          today: DateTime(2026, 12, 19),
          legacyStreak: 4,
          legacyStreakThrough: '2026-12-17',
        ),
        1,
      );
    });
  });

  group('AppDatabase habit completion history', () {
    late AppDatabase database;

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await database.close();
    });

    test(
      'toggle records and removes a completion for the selected date',
      () async {
        final today = DateTime(2026, 12, 19);
        final habit = await database.addHabit('Daily reading');

        await database.toggleHabit(habit, today: today);
        var savedHabit = (await database.getAllHabits(today: today)).single;
        expect(savedHabit.completedToday, isTrue);
        expect(savedHabit.streak, 1);
        expect(await database.getHabitCompletionDates(habit.id), [
          '2026-12-19',
        ]);

        await database.toggleHabit(savedHabit, today: today);
        savedHabit = (await database.getAllHabits(today: today)).single;
        expect(savedHabit.completedToday, isFalse);
        expect(savedHabit.streak, 0);
        expect(await database.getHabitCompletionDates(habit.id), isEmpty);
      },
    );

    test('a missed day clears the streak on the following day', () async {
      final firstDay = DateTime(2026, 12, 17);
      final habit = await database.addHabit('Daily reading');

      await database.toggleHabit(habit, today: firstDay);
      var savedHabit = (await database.getAllHabits(
        today: DateTime(2026, 12, 18),
      )).single;
      expect(savedHabit.streak, 1);
      expect(savedHabit.completedToday, isFalse);

      savedHabit = (await database.getAllHabits(today: DateTime(2026, 12, 19)))
          .single;
      expect(savedHabit.streak, 0);
      expect(savedHabit.completedToday, isFalse);
    });
  });
}
