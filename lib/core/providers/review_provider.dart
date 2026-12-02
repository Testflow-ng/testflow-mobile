import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';

import '../share/share_invite.dart';
import 'app_providers.dart';

/// Asking for a rating, sparingly.
///
/// Both stores provide a native in-app prompt and both forbid the pattern this
/// replaces — a custom "do you like the app?" dialog that routes happy users to
/// the store and unhappy ones to a feedback form. Apple rejects for it
/// explicitly. So: the OS sheet, unmodified, and no pre-question.
///
/// The OS also rate-limits it (Apple allows three prompts per year per user and
/// may show nothing at all), which means every prompt spent on a bad moment is
/// gone. Hence the rules below.
///
/// **When it asks:** after a student has finished at least [_minSessions]
/// papers, has just scored well, and has not been asked in [_cooldown]. That is
/// deliberately narrow — the request lands right after the app has done the
/// thing it exists to do, which is the only honest time to ask.
///
/// **When it never asks:** after a poor score, on a first session, on any error
/// screen, or anywhere near the exam runtime.
class ReviewNotifier extends Notifier<void> {
  static const _keyLastAsked = 'review_last_asked';
  static const _keyCompleted = 'review_sessions_seen';

  /// Enough use to have an opinion worth leaving.
  static const _minSessions = 3;

  /// Long enough that a second ask is a new season of use, not nagging.
  static const _cooldown = Duration(days: 120);

  /// Below this a prompt is asking someone to rate an app while they are
  /// disappointed in themselves.
  static const _minScore = 60;

  @override
  void build() {}

  /// Call after a result screen renders. Returns whether a prompt was shown.
  Future<bool> maybeAskAfterResult({required int score}) async {
    final prefs = ref.read(sharedPreferencesProvider);

    final seen = (prefs.getInt(_keyCompleted) ?? 0) + 1;
    await prefs.setInt(_keyCompleted, seen);

    if (score < _minScore) return false;
    if (seen < _minSessions) return false;

    final lastRaw = prefs.getString(_keyLastAsked);
    final last = lastRaw == null ? null : DateTime.tryParse(lastRaw);
    if (last != null && DateTime.now().difference(last) < _cooldown) {
      return false;
    }

    final review = InAppReview.instance;
    if (!await review.isAvailable()) return false;

    // Recorded before the call, not after: the OS may silently decline to show
    // anything, and there is no callback telling us either way. Recording
    // first means a declined prompt still costs the cooldown, which is the
    // safe direction to be wrong in.
    await prefs.setString(_keyLastAsked, DateTime.now().toIso8601String());

    try {
      await review.requestReview();
      return true;
    } catch (error) {
      debugPrint('ReviewNotifier: could not request a review — $error');
      return false;
    }
  }

  /// The explicit "Rate TestFlow" row in settings.
  ///
  /// Goes straight to the store listing rather than the in-app sheet: the
  /// student asked for it, and the in-app prompt may silently show nothing,
  /// which from a tapped menu row reads as a broken button.
  Future<void> openStoreListing() async {
    final uri = Uri.parse(AppLinks.invite);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

final reviewProvider = NotifierProvider<ReviewNotifier, void>(
  ReviewNotifier.new,
);
