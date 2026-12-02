import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../notifications/notification_service.dart';
import 'streak_provider.dart';

// ─── SharedPreferences Provider ──────────────────────────────────────────────
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override this in main()');
});

// ─── Onboarding Completed Provider ───────────────────────────────────────────
class OnboardingNotifier extends Notifier<bool> {
  static const _key = 'onboarding_done';

  @override
  bool build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getBool(_key) ?? false;
  }

  void complete() {
    state = true;
    ref.read(sharedPreferencesProvider).setBool(_key, true);
  }
}

final onboardingProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);

// ─── Notifications Enabled Provider ──────────────────────────────────────────
/// Whether evening reminders are on, and the local state they are scheduled
/// from.
///
/// Two dates live here rather than on the server because they are only ever
/// needed by the on-device scheduler, and because a reminder has to work with
/// no connection at all:
///
/// * [lastPracticedAt] — the day's goal. Set it and this evening goes quiet.
/// * [lastOpenedAt] — whether the app has been opened today, which is the
///   difference between "come back" and "keep going".
class NotificationsNotifier extends Notifier<bool> {
  static const _key = 'notifications_enabled';
  static const _keyPracticed = 'last_practiced_at';
  static const _keyOpened = 'last_opened_at';

  /// Default off. Reminders are something a student opts into — defaulting a
  /// notification on and asking forgiveness is how apps get muted at the OS
  /// level, which cannot be undone from inside the app.
  @override
  bool build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getBool(_key) ?? false;
  }

  DateTime? get lastPracticedAt => _readDate(_keyPracticed);
  DateTime? get lastOpenedAt => _readDate(_keyOpened);

  DateTime? _readDate(String key) {
    final raw = ref.read(sharedPreferencesProvider).getString(key);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> _writeDate(String key, DateTime value) => ref
      .read(sharedPreferencesProvider)
      .setString(key, value.toIso8601String());

  /// Turn reminders on or off. Returns the state it settled on — which may be
  /// `false` even after a request to enable, if the OS refused permission.
  Future<bool> setEnabled(bool enabled) async {
    if (enabled) {
      final granted = await NotificationService.instance.requestPermission();
      if (!granted) {
        state = false;
        await ref.read(sharedPreferencesProvider).setBool(_key, false);
        return false;
      }
    }
    state = enabled;
    await ref.read(sharedPreferencesProvider).setBool(_key, enabled);
    await resync();
    return enabled;
  }

  Future<bool> toggle() => setEnabled(!state);

  /// Call when the student finishes a paper: today is done, so tonight stays
  /// quiet.
  Future<void> markPracticedToday() async {
    await _writeDate(_keyPracticed, DateTime.now());
    await resync();
  }

  /// Call when the app comes to the foreground. Also the moment the schedule
  /// is rebuilt from current state — the copy is chosen at schedule time, so
  /// this is what keeps it honest.
  Future<void> markOpened() async {
    await _writeDate(_keyOpened, DateTime.now());
    await resync();
  }

  Future<void> resync() async {
    await NotificationService.instance.sync(
      enabled: state,
      streak: ref.read(streakProvider),
      lastPracticedAt: lastPracticedAt,
      lastOpenedAt: lastOpenedAt,
    );
  }
}

final notificationsProvider = NotifierProvider<NotificationsNotifier, bool>(
  NotificationsNotifier.new,
);
