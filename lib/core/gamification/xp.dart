import 'dart:math' as math;

import '../models/exam.dart';

/// Experience points and levels, derived from papers already sat.
///
/// ## Why derived and not stored
///
/// Every input is already on the device: the session list has the score, the
/// question count and the date. Computing XP from it means there is no new
/// endpoint, no migration, no field that can drift out of sync with the exams
/// it is supposed to describe — and it is correct offline, immediately, from
/// the cached list.
///
/// It also means XP cannot be farmed by a bug in one place and spent in
/// another. There is one function, and it is a pure one.
///
/// ## The formula, and what it rewards
///
/// ```
///   10  for finishing a paper at all
///  + 2  per correct answer
/// + 25  for a perfect score
/// ```
///
/// Finishing is worth something on its own, because abandoning papers is the
/// habit this app most needs to break. The bulk comes per *correct* answer
/// rather than per question, so a student cannot climb by starting fifty-
/// question papers and guessing — but the flat completion award means a hard
/// paper gone badly still moves the number, which is when encouragement
/// matters most.
class Xp {
  Xp._();

  static const completionAward = 10;
  static const perCorrectAnswer = 2;
  static const perfectScoreBonus = 25;

  /// XP earned from a single finished paper. Unfinished papers earn nothing —
  /// there is no score to judge and the exam is still open.
  static int forSession(SessionSummary session) {
    if (session.isInProgress || session.score == null) return 0;

    final correct = session.correctCount ?? 0;
    var total = completionAward + correct * perCorrectAnswer;
    if (session.score == 100 && session.totalQuestions > 0) {
      total += perfectScoreBonus;
    }
    return total;
  }

  static int forSessions(Iterable<SessionSummary> sessions) =>
      sessions.fold(0, (sum, s) => sum + forSession(s));

  // ─── Levels ───────────────────────────────────────────────────────────────

  /// Total XP needed to *reach* a level. Level 1 starts at zero.
  ///
  /// `50 · (n−1) · n` — so 100, 300, 600, 1000, 1500. The gaps widen by a
  /// constant 100 each time, which is gentle enough that the early levels
  /// arrive within the first few sessions and steep enough that level 20 is a
  /// term's work rather than a fortnight's.
  static int xpToReach(int level) {
    if (level <= 1) return 0;
    return 50 * (level - 1) * level;
  }

  static int levelFor(int xp) {
    if (xp <= 0) return 1;
    // Inverse of the quadratic, floored: solving 50n² − 50n − xp = 0.
    final level = ((1 + math.sqrt(1 + 4 * xp / 50)) / 2).floor();
    return math.max(1, level);
  }

  /// How far through the current level, 0..1.
  static double progressWithin(int xp) {
    final level = levelFor(xp);
    final floor = xpToReach(level);
    final ceiling = xpToReach(level + 1);
    if (ceiling <= floor) return 1;
    return ((xp - floor) / (ceiling - floor)).clamp(0.0, 1.0);
  }

  static int xpUntilNextLevel(int xp) =>
      math.max(0, xpToReach(levelFor(xp) + 1) - xp);

  /// A name for the level band.
  ///
  /// Bands rather than a name per level: twenty invented titles is a glossary
  /// nobody reads, and five is a ladder you can see yourself on.
  static String titleFor(int level) {
    if (level >= 25) return 'Legend';
    if (level >= 15) return 'Scholar';
    if (level >= 9) return 'Regular';
    if (level >= 4) return 'Starter';
    return 'Fresher';
  }
}
