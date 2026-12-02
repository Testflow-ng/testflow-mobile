import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/notifications/reminder_copy.dart';

/// The scheduling rules, tested without the plugin: what matters is which
/// message a given state produces and that it is stable for a day.
void main() {
  test('a finished day gets no reminder at all', () {
    expect(
      ReminderCopy.pick(
        goalDoneToday: true,
        openedToday: true,
        streak: 9,
        seed: 1,
      ),
      isNull,
    );
  });

  test('an active streak is mentioned, and the number is filled in', () {
    final lines = {
      for (var seed = 0; seed < 40; seed++)
        ReminderCopy.pick(
          goalDoneToday: false,
          openedToday: true,
          streak: 7,
          seed: seed,
        )!,
    };
    expect(lines.every(ReminderCopy.streakAtRisk.contains), isFalse,
        reason: 'templates should be interpolated, not returned raw');
    expect(lines.any((l) => l.contains('7')), isTrue);
    expect(lines.any((l) => l.contains('{streak}')), isFalse,
        reason: 'an un-substituted placeholder would ship to a lock screen');
  });

  test('no streak never claims there is one', () {
    for (var seed = 0; seed < 40; seed++) {
      final line = ReminderCopy.pick(
        goalDoneToday: false,
        openedToday: false,
        streak: 0,
        seed: seed,
      )!;
      expect(ReminderCopy.comeBack, contains(line));
      expect(line.toLowerCase().contains('streak'), isFalse);
    }
  });

  test('the same day and slot always picks the same line', () {
    String pick() => ReminderCopy.pick(
          goalDoneToday: false,
          openedToday: true,
          streak: 3,
          seed: 20260816 * 10 + 1,
        )!;
    expect(pick(), pick());
  });

  test('the pool is varied enough not to repeat daily', () {
    final seen = <String>{};
    for (var day = 0; day < 14; day++) {
      seen.add(ReminderCopy.pick(
        goalDoneToday: false,
        openedToday: false,
        streak: 0,
        seed: day * 10,
      )!);
    }
    expect(seen.length, greaterThan(2));
  });
}
