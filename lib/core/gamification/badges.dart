import 'package:hugeicons/hugeicons.dart';

import '../models/exam.dart';
import '../theme/subject_palette.dart';

/// One thing worth being pleased about.
class BadgeDef {
  final String id;
  final String name;

  /// Its own glyph.
  ///
  /// Twelve badges sharing one medal icon is not a badge set, it is a list
  /// with decoration — nothing distinguishes "Early bird" from "Comeback"
  /// except the words, so the grid reads as generated. Each one gets a mark
  /// that means something on its own.
  final List<List<dynamic>> icon;

  /// Shown before it is earned. Says what to do, not what it is.
  final String requirement;

  /// Shown after. Says what happened.
  final String earnedBlurb;

  const BadgeDef({
    required this.id,
    required this.name,
    required this.icon,
    required this.requirement,
    required this.earnedBlurb,
  });

  /// A few degrees of tilt, derived from the id so it never changes between
  /// launches. Stamps are pressed by hand and land slightly crooked; a grid of
  /// perfectly square tiles is the thing that looks machine-made.
  double get tilt {
    var hash = 0;
    for (final unit in id.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return ((hash % 9) - 4) * 0.018;
  }
}

class EarnedBadge {
  final BadgeDef def;
  final bool earned;

  /// 0..1 toward earning it. Null when there is nothing sensible to show a bar
  /// for — "score 100%" is not 40% done because you got 40%.
  final double? progress;

  /// e.g. "3 / 7 days". Null when [progress] is null.
  final String? progressLabel;

  const EarnedBadge({
    required this.def,
    required this.earned,
    this.progress,
    this.progressLabel,
  });
}

/// The badge set, and the rules that unlock them.
///
/// ## What is here and what is deliberately not
///
/// Every badge below is computed from data the app already has: the session
/// list and the local streak. Nothing needs a new endpoint or a new field.
///
/// They reward things worth rewarding — finishing, coming back, breadth,
/// accuracy — and specifically not *time spent*. A badge for hours logged
/// rewards leaving the app open, which is the opposite of what a revision tool
/// should encourage.
///
/// Nothing here is losable. A streak can lapse, but an earned badge stays
/// earned: taking something back for inactivity is a punishment, and the app
/// is competing with a student's actual exams, not for their loyalty.
class Badges {
  Badges._();

  static const all = [
    BadgeDef(
      id: 'first_paper',
      icon: HugeIcons.strokeRoundedNoteEdit,
      name: 'First paper',
      requirement: 'Finish one exam',
      earnedBlurb: 'You sat your first paper.',
    ),
    BadgeDef(
      id: 'perfect',
      icon: HugeIcons.strokeRoundedTarget02,
      name: 'Clean sheet',
      requirement: 'Score 100% on any paper',
      earnedBlurb: 'Every single one correct.',
    ),
    BadgeDef(
      id: 'streak_7',
      icon: HugeIcons.strokeRoundedFire,
      name: 'Seven days',
      requirement: 'Practise 7 days in a row',
      earnedBlurb: 'A full week without missing a day.',
    ),
    BadgeDef(
      id: 'streak_30',
      icon: HugeIcons.strokeRoundedCalendarCheckIn01,
      name: 'A month',
      requirement: 'Practise 30 days in a row',
      earnedBlurb: 'Thirty days straight. That is a habit now.',
    ),
    BadgeDef(
      id: 'century',
      icon: HugeIcons.strokeRoundedAward01,
      name: 'Century',
      requirement: 'Answer 100 questions correctly',
      earnedBlurb: 'A hundred right answers.',
    ),
    BadgeDef(
      id: 'five_hundred',
      icon: HugeIcons.strokeRoundedCrown,
      name: 'Five hundred',
      requirement: 'Answer 500 questions correctly',
      earnedBlurb: 'Five hundred right answers.',
    ),
    BadgeDef(
      id: 'breadth',
      icon: HugeIcons.strokeRoundedGridView,
      name: 'All-rounder',
      requirement: 'Sit a paper in 5 different subjects',
      earnedBlurb: 'Five subjects, not just the easy one.',
    ),
    BadgeDef(
      id: 'depth',
      icon: HugeIcons.strokeRoundedLayers01,
      name: 'Specialist',
      requirement: 'Sit 10 papers in one subject',
      earnedBlurb: 'Ten papers in a single subject.',
    ),
    BadgeDef(
      id: 'comeback',
      icon: HugeIcons.strokeRoundedUndo,
      name: 'Comeback',
      requirement: 'Pass a subject you previously failed',
      earnedBlurb: 'You failed it, went back, and passed it.',
    ),
    BadgeDef(
      id: 'marathon',
      icon: HugeIcons.strokeRoundedWorkoutRun,
      name: 'Marathon',
      requirement: 'Finish a 50-question paper',
      earnedBlurb: 'Fifty questions in one sitting.',
    ),
    BadgeDef(
      id: 'night_owl',
      icon: HugeIcons.strokeRoundedMoon02,
      name: 'Night owl',
      requirement: 'Finish a paper after 11pm',
      earnedBlurb: 'Revising past eleven.',
    ),
    BadgeDef(
      id: 'early_bird',
      icon: HugeIcons.strokeRoundedSun03,
      name: 'Early bird',
      requirement: 'Finish a paper before 7am',
      earnedBlurb: 'Up and working before seven.',
    ),
  ];

  /// Evaluates every badge against the student's record.
  static List<EarnedBadge> evaluate({
    required List<SessionSummary> sessions,
    required int currentStreak,
    required int longestStreak,
  }) {
    final done =
        sessions.where((s) => !s.isInProgress && s.score != null).toList();

    final correct = done.fold(0, (sum, s) => sum + (s.correctCount ?? 0));
    final subjects = done.map((s) => subjectPrefix(s.subjectCode)).toSet();

    final perSubject = <String, int>{};
    for (final s in done) {
      final key = s.subjectCode.toUpperCase();
      perSubject[key] = (perSubject[key] ?? 0) + 1;
    }
    final deepest = perSubject.values.isEmpty
        ? 0
        : perSubject.values.reduce((a, b) => a > b ? a : b);

    // Comeback: in some subject, a pass that happened after a fail. Ordered by
    // date rather than by list position, because the list is newest-first and
    // "after" has to mean in time.
    var comeback = false;
    final bySubject = <String, List<SessionSummary>>{};
    for (final s in done) {
      bySubject.putIfAbsent(s.subjectCode.toUpperCase(), () => []).add(s);
    }
    for (final entry in bySubject.entries) {
      final ordered = [...entry.value]..sort((a, b) =>
          (a.submittedAt ?? DateTime(0))
              .compareTo(b.submittedAt ?? DateTime(0)));
      var failed = false;
      for (final s in ordered) {
        if ((s.score ?? 0) < 50) {
          failed = true;
        } else if (failed && (s.score ?? 0) >= 50) {
          comeback = true;
          break;
        }
      }
      if (comeback) break;
    }

    bool anyAt(bool Function(DateTime at) test) => done.any(
          (s) => s.submittedAt != null && test(s.submittedAt!.toLocal()),
        );

    final results = <String, EarnedBadge>{};
    EarnedBadge count(BadgeDef def, int have, int need) => EarnedBadge(
          def: def,
          earned: have >= need,
          progress: (have / need).clamp(0.0, 1.0),
          progressLabel: '$have of $need',
        );
    EarnedBadge flag(BadgeDef def, bool earned) =>
        EarnedBadge(def: def, earned: earned);

    for (final def in all) {
      results[def.id] = switch (def.id) {
        'first_paper' => count(def, done.length, 1),
        'perfect' => flag(def, done.any((s) => s.score == 100)),
        'streak_7' => count(def, longestStreak, 7),
        'streak_30' => count(def, longestStreak, 30),
        'century' => count(def, correct, 100),
        'five_hundred' => count(def, correct, 500),
        'breadth' => count(def, subjects.length, 5),
        'depth' => count(def, deepest, 10),
        'comeback' => flag(def, comeback),
        'marathon' => flag(def, done.any((s) => s.totalQuestions >= 50)),
        'night_owl' => flag(def, anyAt((at) => at.hour >= 23)),
        'early_bird' => flag(def, anyAt((at) => at.hour < 7)),
        _ => flag(def, false),
      };
    }

    // Earned first, then the ones closest to being earned — so the screen
    // opens on achievement and the next row is a nudge, not a wall of locks.
    final list = all.map((d) => results[d.id]!).toList()
      ..sort((a, b) {
        if (a.earned != b.earned) return a.earned ? -1 : 1;
        return (b.progress ?? 0).compareTo(a.progress ?? 0);
      });
    return list;
  }
}
