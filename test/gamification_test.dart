import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/gamification/badges.dart';
import 'package:testflow/core/gamification/xp.dart';
import 'package:testflow/core/models/exam.dart';

SessionSummary paper({
  String subject = 'MTH102',
  int score = 80,
  int correct = 8,
  int total = 10,
  DateTime? at,
  String status = 'submitted',
}) =>
    SessionSummary(
      id: 'x',
      subjectCode: subject,
      status: status,
      score: status == 'submitted' ? score : null,
      correctCount: status == 'submitted' ? correct : null,
      totalQuestions: total,
      submittedAt: at ?? DateTime(2026, 8, 16, 14),
    );

void main() {
  group('XP', () {
    test('an unfinished paper earns nothing', () {
      expect(Xp.forSession(paper(status: 'in_progress')), 0);
    });

    test('completion plus correct answers', () {
      // 10 + 8*2 = 26
      expect(Xp.forSession(paper(score: 80, correct: 8)), 26);
    });

    test('a perfect score carries a bonus', () {
      // 10 + 10*2 + 25 = 55
      expect(Xp.forSession(paper(score: 100, correct: 10, total: 10)), 55);
    });

    test('a bad paper still pays for finishing', () {
      expect(Xp.forSession(paper(score: 0, correct: 0)), Xp.completionAward);
    });

    test('guessing a long paper beats nothing but loses to accuracy', () {
      final guessed = Xp.forSession(paper(score: 20, correct: 10, total: 50));
      final accurate = Xp.forSession(paper(score: 100, correct: 10, total: 10));
      expect(accurate, greaterThan(guessed));
    });
  });

  group('levels', () {
    test('thresholds are the documented quadratic', () {
      expect(Xp.xpToReach(1), 0);
      expect(Xp.xpToReach(2), 100);
      expect(Xp.xpToReach(3), 300);
      expect(Xp.xpToReach(5), 1000);
    });

    test('levelFor is the exact inverse at every boundary', () {
      for (var level = 1; level <= 40; level++) {
        final floor = Xp.xpToReach(level);
        expect(Xp.levelFor(floor), level, reason: 'at the floor of $level');
        expect(Xp.levelFor(floor + 1), level, reason: 'just inside $level');
        if (level > 1) {
          expect(Xp.levelFor(floor - 1), level - 1,
              reason: 'just below the floor of $level');
        }
      }
    });

    test('progress runs 0 to 1 within a level and never escapes it', () {
      expect(Xp.progressWithin(100), 0);
      expect(Xp.progressWithin(200), closeTo(0.5, 0.01));
      expect(Xp.progressWithin(299), lessThan(1));
      for (final xp in [0, 1, 99, 100, 5000, 999999]) {
        expect(Xp.progressWithin(xp), inInclusiveRange(0, 1));
      }
    });

    test('negative or zero XP is level 1, not a crash', () {
      expect(Xp.levelFor(0), 1);
      expect(Xp.levelFor(-50), 1);
    });
  });

  group('badges', () {
    List<EarnedBadge> run(List<SessionSummary> s, {int longest = 0}) =>
        Badges.evaluate(
            sessions: s, currentStreak: longest, longestStreak: longest);

    bool earned(List<EarnedBadge> b, String id) =>
        b.firstWhere((x) => x.def.id == id).earned;

    test('nothing is earned from nothing', () {
      final b = run([]);
      expect(b.every((x) => !x.earned), isTrue);
    });

    test('first paper unlocks on one finished paper', () {
      expect(earned(run([paper()]), 'first_paper'), isTrue);
    });

    test('an in-progress paper does not count as a paper', () {
      expect(
          earned(run([paper(status: 'in_progress')]), 'first_paper'), isFalse);
    });

    test('comeback needs the pass to come after the fail, not before', () {
      final failThenPass = [
        paper(score: 30, at: DateTime(2026, 8, 1)),
        paper(score: 70, at: DateTime(2026, 8, 5)),
      ];
      final passThenFail = [
        paper(score: 70, at: DateTime(2026, 8, 1)),
        paper(score: 30, at: DateTime(2026, 8, 5)),
      ];
      expect(earned(run(failThenPass), 'comeback'), isTrue);
      expect(earned(run(passThenFail), 'comeback'), isFalse);
    });

    test('comeback does not span different subjects', () {
      expect(
        earned(
          run([
            paper(subject: 'MTH102', score: 30, at: DateTime(2026, 8, 1)),
            paper(subject: 'ECO102', score: 70, at: DateTime(2026, 8, 5)),
          ]),
          'comeback',
        ),
        isFalse,
      );
    });

    test('breadth counts departments, not papers', () {
      final fiveInOne = List.generate(5, (_) => paper(subject: 'MTH102'));
      expect(earned(run(fiveInOne), 'breadth'), isFalse);
      final five = ['MTH', 'ECO', 'BIO', 'CHM', 'ACC']
          .map((p) => paper(subject: '${p}102'))
          .toList();
      expect(earned(run(five), 'breadth'), isTrue);
    });

    test('time-of-day badges read the local hour', () {
      expect(
          earned(run([paper(at: DateTime(2026, 8, 16, 23, 30))]), 'night_owl'),
          isTrue);
      expect(
          earned(run([paper(at: DateTime(2026, 8, 16, 6, 30))]), 'early_bird'),
          isTrue);
      expect(earned(run([paper(at: DateTime(2026, 8, 16, 14))]), 'night_owl'),
          isFalse);
    });

    test('earned badges sort ahead of unearned', () {
      final b = run([paper()], longest: 0);
      final firstUnearned = b.indexWhere((x) => !x.earned);
      final lastEarned = b.lastIndexWhere((x) => x.earned);
      expect(lastEarned, lessThan(firstUnearned));
    });
  });
}
