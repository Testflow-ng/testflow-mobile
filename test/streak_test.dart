import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/providers/streak_provider.dart';

/// The run-length rule, which is the whole streak.
void main() {
  final now = DateTime(2026, 8, 16);
  DateTime day(int offset) => now.subtract(Duration(days: offset));

  test('no practice is no streak', () {
    expect(StreakNotifier.runLength(const [], now: now), 0);
  });

  test('today alone is one', () {
    expect(StreakNotifier.runLength([day(0)], now: now), 1);
  });

  test('consecutive days accumulate', () {
    expect(
      StreakNotifier.runLength([day(3), day(2), day(1), day(0)], now: now),
      4,
    );
  });

  test('yesterday still counts, because the day is not over', () {
    // 9am, nothing done yet today: the run is alive, not broken.
    expect(StreakNotifier.runLength([day(2), day(1)], now: now), 2);
  });

  test('a two-day gap breaks it', () {
    expect(StreakNotifier.runLength([day(5), day(4), day(3)], now: now), 0);
  });

  test('a gap mid-history only counts the recent run', () {
    expect(
      StreakNotifier.runLength(
        [day(9), day(8), day(7), day(1), day(0)],
        now: now,
      ),
      2,
    );
  });

  test('the same day twice does not double-count', () {
    expect(
      StreakNotifier.runLength(
        [day(1), day(0), day(0), DateTime(2026, 8, 16, 23, 59)],
        now: now,
      ),
      2,
    );
  });

  test('times of day are ignored, only the calendar date matters', () {
    expect(
      StreakNotifier.runLength(
        [DateTime(2026, 8, 15, 23, 50), DateTime(2026, 8, 16, 0, 10)],
        now: now,
      ),
      2,
    );
  });
}
