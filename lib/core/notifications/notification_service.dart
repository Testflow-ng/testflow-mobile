import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_copy.dart';

/// Evening study reminders, scheduled on the device.
///
/// ## Why it works offline
///
/// Nothing here talks to a server. Every reminder is an alarm handed to the
/// operating system with a wall-clock time and a body string attached; iOS and
/// Android hold the queue and fire them whether or not the app is running and
/// whether or not the phone has data. That is also the limitation: the text is
/// chosen when the reminder is *scheduled*, not when it fires, so the app
/// re-reads the student's state and reschedules whenever it comes to the
/// foreground.
///
/// ## The window
///
/// Two a day, in the 8pm–11:59pm window, at times jittered per day rather than
/// fixed. A notification that lands at exactly 20:00 every evening becomes
/// furniture within a week; one that varies keeps being noticed. The jitter is
/// seeded from the date, so scheduling twice on the same day produces the same
/// two times rather than shuffling them.
///
/// ## When it stays quiet
///
/// [sync] is the single entry point, and it cancels everything first. If the
/// day's goal is already done, nothing is scheduled for that evening — the
/// student practised, which is the entire thing the reminder exists to
/// produce. Tomorrow's pair still goes out, because tomorrow is a fresh day.
class NotificationService {
  NotificationService._();

  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// One channel, so a student silencing reminders in Android settings silences
  /// exactly these and nothing else the app might add later.
  static const _channelId = 'streak_reminders';
  static const _channelName = 'Study reminders';
  static const _channelDescription =
      'Evening nudges to keep your practice streak going.';

  /// Ids are derived, never random, so [sync] can cancel precisely what it
  /// scheduled. Two slots a day across a rolling window.
  static const _idBase = 4200;
  static const _slotsPerDay = 2;

  /// How many days ahead to fill. The OS caps pending notifications (64 on
  /// iOS), and a week is far longer than the app will realistically go without
  /// being opened and resynced.
  static const _daysAhead = 7;

  /// iOS is switched off for now, on request. Everything below still compiles
  /// and runs there; it simply schedules nothing and never asks for
  /// permission, so no prompt appears and the Settings toggle reports honestly
  /// that it could not be enabled.
  ///
  /// Flip this to re-enable — there is no other iOS-specific branch.
  static const _iosEnabled = false;

  bool get _supported => !Platform.isIOS || _iosEnabled;

  // ─── Setup ────────────────────────────────────────────────────────────────

  /// Call once during startup, before [sync]. Safe to call again.
  Future<void> init() async {
    if (_ready || !_supported) return;

    tz_data.initializeTimeZones();
    try {
      // The device's own zone, not UTC and not a guess: "8pm" has to mean 8pm
      // where the student is, including after they travel.
      // v5 returns a TimezoneInfo, not a String — `.identifier` is the IANA
      // name `timezone` wants.
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (error) {
      // A missing or unrecognised zone must not take the app down over a
      // reminder; the plugin falls back to UTC and the times drift, which is
      // survivable in a way that a crash on launch is not.
      debugPrint('NotificationService: could not resolve timezone — $error');
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          // Permission is requested later, from a screen where the student has
          // context for it — never at launch. See [requestPermission].
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: _channelDescription,
            importance: Importance.defaultImportance,
          ),
        );

    _ready = true;
  }

  /// Asks the OS for permission, returning whether it was granted.
  ///
  /// Call this from the notifications toggle, not from startup. An OS
  /// permission prompt is a one-shot resource — refused once, it usually
  /// cannot be asked again — and asking cold, before the student has any idea
  /// what the app would send, is how you burn it.
  Future<bool> requestPermission() async {
    if (!_supported) return false;
    await init();

    if (Platform.isIOS) {
      final granted = await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return granted ?? false;
    }

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? false;
  }

  // ─── Scheduling ───────────────────────────────────────────────────────────

  /// Cancels everything and re-lays the schedule from the student's state.
  ///
  /// The only method a screen should call. Run it after anything that changes
  /// the answer: finishing an exam, toggling the setting, or returning to the
  /// foreground.
  Future<void> sync({
    required bool enabled,
    required int streak,
    required DateTime? lastPracticedAt,
    required DateTime? lastOpenedAt,
  }) async {
    if (!_supported) return;
    await init();
    await cancelAll();
    if (!enabled) return;

    final now = tz.TZDateTime.now(tz.local);

    for (var day = 0; day < _daysAhead; day++) {
      final date = now.add(Duration(days: day));
      final isToday = day == 0;

      // Today is the only day whose state is knowable. Future days assume the
      // goal is not yet done, which is true at the moment they are scheduled;
      // the next sync corrects them.
      final goalDone = isToday && _isSameDay(lastPracticedAt, now);
      final openedToday = isToday && _isSameDay(lastOpenedAt, now);
      if (goalDone) continue;

      for (var slot = 0; slot < _slotsPerDay; slot++) {
        final when = _slotTime(date, slot);
        // Skip anything already past — the OS would either fire it instantly
        // or reject it, and a reminder arriving the moment you open the app is
        // worse than none.
        if (!when.isAfter(now)) continue;

        final body = ReminderCopy.pick(
          goalDoneToday: goalDone,
          openedToday: openedToday,
          streak: streak,
          seed: _seedFor(date, slot),
        );
        if (body == null) continue;

        await _schedule(id: _idFor(date, slot), body: body, when: when);
      }
    }
  }

  Future<void> cancelAll() async {
    await init();
    await _plugin.cancelAll();
  }

  /// What is currently queued. Useful for checking the schedule by hand.
  Future<List<PendingNotificationRequest>> pending() async {
    await init();
    return _plugin.pendingNotificationRequests();
  }

  Future<void> _schedule({
    required int id,
    required String body,
    required tz.TZDateTime when,
  }) async {
    await _plugin.zonedSchedule(
      id: id,
      title: 'TestFlow',
      body: body,
      scheduledDate: when,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      // inexact: these are nudges, not alarms. Exact alarms need a special
      // permission on Android 12+ that the OS may refuse outright, and being
      // twenty minutes late to say "go and read" costs nothing.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  // ─── Times ────────────────────────────────────────────────────────────────

  /// The two evening slots for a date, jittered within the 8pm–11:59pm window.
  ///
  /// Slot 0 lands between 20:00 and 21:30, slot 1 between 21:45 and 23:30 —
  /// spread far enough apart that two reminders never arrive back to back, and
  /// both comfortably inside the window.
  static tz.TZDateTime _slotTime(tz.TZDateTime date, int slot) {
    final random = Random(_seedFor(date, slot));
    final (startHour, startMinute, spanMinutes) =
        slot == 0 ? (20, 0, 90) : (21, 45, 105);
    final offset = random.nextInt(spanMinutes);

    return tz.TZDateTime(
      tz.local,
      date.year,
      date.month,
      date.day,
      startHour,
      startMinute,
    ).add(Duration(minutes: offset));
  }

  /// Stable per date and slot, so rescheduling is idempotent.
  static int _seedFor(DateTime date, int slot) =>
      (date.year * 10000 + date.month * 100 + date.day) * 10 + slot;

  static int _idFor(DateTime date, int slot) =>
      _idBase + (date.difference(DateTime(2020)).inDays * _slotsPerDay) + slot;

  static bool _isSameDay(DateTime? a, DateTime b) =>
      a != null && a.year == b.year && a.month == b.month && a.day == b.day;
}
