import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_providers.dart';
import 'auth_provider.dart';

/// The practice streak, counted on the device.
///
/// ## Why locally
///
/// The streak is the one number in the app with emotional weight, and it was
/// coming from the server — so with no connection it read as zero, which for a
/// student on a nine-day run is not a missing number, it is a lie. Worse, the
/// evening reminder is built from it, and a reminder that says "your streak is
/// looking at you" while the app shows nothing is incoherent.
///
/// The device already knows everything needed: which days a paper was
/// finished. That is stored as a list of dates and the run is computed from it,
/// so the number is correct offline, instantly, and without a round trip.
///
/// ## Reconciling with the server
///
/// The server keeps its own count, and it is not wrong — it just knows about
/// days the phone did not see, because the student practised on the website.
/// The two are merged by taking the **higher**, which is the only merge that
/// cannot take a day away from someone who earned it. The failure mode is
/// generosity, which is the right way round for a motivational counter.
class StreakNotifier extends Notifier<int> {
  static const _key = 'practice_days';

  /// Roughly a term. Long enough that no realistic run is truncated, short
  /// enough that the list stays small.
  static const _keepDays = 120;

  @override
  int build() {
    // Rebuilds when the signed-in user changes, so one account's run never
    // shows under another's name.
    ref.watch(authProvider.select((s) => s.user?.id));
    return _merged();
  }

  List<DateTime> _storedDays() {
    final raw = ref.read(sharedPreferencesProvider).getStringList(_key) ?? [];
    return raw.map(DateTime.tryParse).whereType<DateTime>().map(_dayOf).toList()
      ..sort();
  }

  static DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  /// The run of consecutive days ending today or yesterday.
  ///
  /// Yesterday counts as still alive: at 9am you have not broken anything by
  /// not having practised yet today, and showing the streak collapse overnight
  /// would punish someone who is about to keep it.
  static int runLength(List<DateTime> days, {DateTime? now}) {
    if (days.isEmpty) return 0;
    final today = _dayOf(now ?? DateTime.now());
    final unique = days.map(_dayOf).toSet().toList()..sort();
    final last = unique.last;

    final sinceLast = today.difference(last).inDays;
    if (sinceLast > 1) return 0;

    var run = 1;
    for (var i = unique.length - 1; i > 0; i--) {
      if (unique[i].difference(unique[i - 1]).inDays == 1) {
        run++;
      } else {
        break;
      }
    }
    return run;
  }

  int _merged() {
    final local = runLength(_storedDays());
    final server = ref.read(authProvider).user?.streakCount ?? 0;
    return local > server ? local : server;
  }

  /// Call when a paper is submitted. Idempotent for the day.
  Future<void> recordPracticeToday() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final today = _dayOf(DateTime.now());
    final days = _storedDays();

    if (!days.any((d) => d == today)) {
      days.add(today);
      final trimmed = days
          .where((d) => today.difference(d).inDays <= _keepDays)
          .map((d) => d.toIso8601String())
          .toList();
      await prefs.setStringList(_key, trimmed);
    }
    state = _merged();
  }

  /// Recompute after the user object changes — the server may know about a day
  /// this device did not see.
  void reconcile() => state = _merged();
}

final streakProvider = NotifierProvider<StreakNotifier, int>(
  StreakNotifier.new,
);
