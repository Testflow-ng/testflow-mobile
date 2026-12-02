import 'dart:math';

/// What the reminders actually say.
///
/// Kept as plain data in its own file so the voice can be edited without going
/// near the scheduling code, and so it is obvious at a glance what the app is
/// putting on someone's lock screen at 9pm.
///
/// Four buckets, because a reminder that ignores what the student has already
/// done is the fastest way to get notifications switched off:
///
/// * [streakAtRisk] — there is a run going and today is still empty. The only
///   bucket allowed to apply pressure, because there is something real to lose.
/// * [noStreak] — nothing to protect, so encouragement rather than urgency.
///   Telling someone they are breaking a streak they do not have is nonsense.
/// * [comeBack] — the app has not been opened today and there is no streak.
/// * [done] — deliberately empty. See [ReminderCopy.pick].
class ReminderCopy {
  ReminderCopy._();

  static const streakAtRisk = [
    'Your streak is looking at you rn 👀',
    'No be today you go break this streak 😭',
    'Omo, today’s streak isn’t going to save itself 😭',
    '{streak} days strong. Don’t stop now.',
    'You dey close to {streak} days o. Finish am 💪',
  ];

  static const noStreak = [
    'One small session. You got this.',
    'Just 5 minutes. Open the app.',
    'Abeg open Flow, make I test my flow stuff 😂',
    'Flow is waiting for you sha 😂',
    'Small practice today? 👀',
  ];

  static const comeBack = [
    'Omo 😭 time to read.',
    'You said you’d study today 👀',
    'You still dey here? Go read something 😂',
    'Your books miss you 😂',
    'Two questions. That’s all. Go 🚀',
  ];

  /// Picks a line for the student's current state.
  ///
  /// [seed] makes the choice deterministic for a given day and slot, so
  /// rescheduling the same evening twice does not swap the message out from
  /// under a notification that is already queued — while still varying day to
  /// day, which is the whole point of having a list.
  ///
  /// Returns null when the day's goal is already done: the correct number of
  /// reminders to send someone who has already practised is zero.
  static String? pick({
    required bool goalDoneToday,
    required bool openedToday,
    required int streak,
    required int seed,
  }) {
    if (goalDoneToday) return null;

    final pool =
        streak > 0 ? streakAtRisk : (openedToday ? noStreak : comeBack);
    final line = pool[Random(seed).nextInt(pool.length)];
    return line.replaceAll('{streak}', '$streak');
  }
}
