import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/models/exam.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/cloud_mascot.dart';
import '../../../shared/widgets/math_text.dart';
import '../../../shared/widgets/one_line_text.dart';
import '../../history/widgets/history_parts.dart' show scorePastel;
import '../result_copy.dart';

const _coral = Pastel(Color(0xFFFFE4DE), Color(0xFFC4320A));
const _line = Color(0xFFE6E9F0);

enum Outcome { correct, wrong, skipped }

Outcome outcomeOf(ResultQuestion q) => q.selectedOption == null
    ? Outcome.skipped
    : q.isCorrect
        ? Outcome.correct
        : Outcome.wrong;

Pastel pastelFor(Outcome o) => switch (o) {
      Outcome.correct => Pastels.mint,
      Outcome.wrong => _coral,
      Outcome.skipped => Pastels.butter,
    };

/// The score card: a ring with the percentage, a cheer that fits the score,
/// and the cloud in a matching mood.
class ScoreHero extends StatelessWidget {
  const ScoreHero({super.key, required this.result});

  final ExamResult result;

  @override
  Widget build(BuildContext context) {
    final p = scorePastel(result.score);
    final pose = result.score >= 70
        ? CloudPose.celebrate
        : result.score >= 50
            ? CloudPose.think
            : CloudPose.sad;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 20),
      decoration: BoxDecoration(
        color: p.fill,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _Ring(score: result.score, color: p.deep),
              const Spacer(),
              CloudMascot(
                pose: pose,
                float: const AlwaysStoppedAnimation(0),
                width: 112,
                grounded: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          OneLineText(
            ResultCopy.headline(result.score),
            alignment: Alignment.centerLeft,
            style: AppTypography.brand(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
              color: Pastels.ink,
            ),
          ),
          const SizedBox(height: 4),
          OneLineText(
            ResultCopy.line(result.score),
            alignment: Alignment.centerLeft,
            style: AppTypography.brand(fontSize: 14, color: p.deep),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Chip(
                  icon: HugeIcons.strokeRoundedBookOpen01,
                  text: result.subjectCode),
              const SizedBox(width: 8),
              Flexible(
                child: _Chip(
                  icon: HugeIcons.strokeRoundedTick02,
                  text: ResultCopy.correctOf(
                    result.correctCount,
                    result.totalQuestions,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.score, required this.color});

  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$score%',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 120,
        child: CustomPaint(
          painter: _RingPainter(score / 100, color),
          child: Center(
            child: Text(
              '$score%',
              style: AppTypography.brand(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: -1,
                color: Pastels.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.share, this.color);

  final double share;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final rect = Offset.zero & size;
    final ring = rect.deflate(stroke / 2);
    canvas.drawArc(
      ring,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (share <= 0) return;
    canvas.drawArc(
      ring,
      -math.pi / 2,
      math.pi * 2 * share.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.share != share || old.color != color;
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text});

  final List<List<dynamic>> icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(34),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(icon, size: 15, color: Pastels.ink),
          const SizedBox(width: 6),
          Flexible(
            child: OneLineText(
              text,
              style: AppTypography.brand(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Pastels.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Correct, wrong and skipped counts as three pastel tiles.
class OutcomeTiles extends StatelessWidget {
  const OutcomeTiles({super.key, required this.questions});

  final List<ResultQuestion> questions;

  @override
  Widget build(BuildContext context) {
    int count(Outcome o) => questions.where((q) => outcomeOf(q) == o).length;
    Widget tile(Outcome o, String label) {
      final p = pastelFor(o);
      return Expanded(
        child: Container(
          height: 84,
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          decoration: BoxDecoration(
            color: p.fill,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OneLineText(
                '${count(o)}',
                style: AppTypography.brand(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Pastels.ink,
                ),
              ),
              const Spacer(),
              OneLineText(
                label,
                style: AppTypography.brand(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: p.deep,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        tile(Outcome.correct, ResultCopy.correct),
        const SizedBox(width: 10),
        tile(Outcome.wrong, ResultCopy.wrong),
        const SizedBox(width: 10),
        tile(Outcome.skipped, ResultCopy.skipped),
      ],
    );
  }
}

/// One question looked back on: status chip, the question, every option with
/// the right one in mint and a wrong pick in coral, then the explanation.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.question});

  final ResultQuestion question;

  @override
  Widget build(BuildContext context) {
    final o = outcomeOf(question);
    final p = pastelFor(o);
    final status = switch (o) {
      Outcome.correct => ResultCopy.correct,
      Outcome.wrong => ResultCopy.wrong,
      Outcome.skipped => ResultCopy.skipped,
    };
    final why = question.explanation?.trim();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              OneLineText(
                ResultCopy.question(question.index + 1),
                style: AppTypography.brand(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Pastels.muted,
                ),
              ),
              const Spacer(),
              Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: p.fill,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    status,
                    style: AppTypography.brand(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: p.deep,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          MathText(
            question.stem,
            style: AppTypography.brand(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.4,
              color: Pastels.ink,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < question.options.length; i++) ...[
            _ReviewOption(
              index: i,
              text: question.options[i],
              right: i == question.correctOption,
              wrongPick: i == question.selectedOption && !question.isCorrect,
            ),
            const SizedBox(height: 8),
          ],
          if (why != null && why.isNotEmpty) ...[
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              decoration: BoxDecoration(
                color: Pastels.lavender.fill,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AppIcon(
                        HugeIcons.strokeRoundedBulb,
                        size: 16,
                        color: Pastels.lavender.deep,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        ResultCopy.why,
                        style: AppTypography.brand(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Pastels.lavender.deep,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  MathText(
                    why,
                    style: AppTypography.brand(
                      fontSize: 14,
                      height: 1.4,
                      color: Pastels.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewOption extends StatelessWidget {
  const _ReviewOption({
    required this.index,
    required this.text,
    required this.right,
    required this.wrongPick,
  });

  final int index;
  final String text;
  final bool right;
  final bool wrongPick;

  @override
  Widget build(BuildContext context) {
    final p = right
        ? Pastels.mint
        : wrongPick
            ? _coral
            : null;
    return Semantics(
      label: right
          ? ResultCopy.rightAnswer
          : wrongPick
              ? ResultCopy.yourAnswer
              : null,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
        decoration: BoxDecoration(
          color: p?.fill ?? Pastels.page,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: right || wrongPick
                    ? AppIcon(
                        right
                            ? HugeIcons.strokeRoundedTick02
                            : HugeIcons.strokeRoundedCancel01,
                        size: 16,
                        strokeWidth: 2.4,
                        color: p!.deep,
                      )
                    : Text(
                        String.fromCharCode(65 + index),
                        style: AppTypography.brand(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Pastels.muted,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MathText(
                text,
                style: AppTypography.brand(
                  fontSize: 14,
                  fontWeight:
                      right || wrongPick ? FontWeight.w700 : FontWeight.w500,
                  color: p?.deep ?? Pastels.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
