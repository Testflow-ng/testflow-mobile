import 'package:flutter/material.dart';

import '../../../core/models/exam.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/cloud_mascot.dart';
import '../../../shared/widgets/one_line_text.dart';
import '../../../shared/widgets/pill_button.dart';
import '../history_copy.dart';

const _coral = Pastel(Color(0xFFFFE4DE), Color(0xFFC4320A));

/// Score colours: mint from 70, butter from 50, soft coral below.
Pastel scorePastel(int score) => score >= 70
    ? Pastels.mint
    : score >= 50
        ? Pastels.butter
        : _coral;

/// A bold section heading, like Home's "Your subjects".
class HistorySection extends StatelessWidget {
  const HistorySection(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return OneLineText(
      text,
      style: AppTypography.brand(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
        color: Pastels.ink,
      ),
    );
  }
}

/// The last ten finished scores as pill bars, oldest to newest, in the same
/// white card as Home's "This week". The newest is blue with its score.
class ScoresChart extends StatelessWidget {
  const ScoresChart({super.key, required this.sessions});

  final List<SessionSummary> sessions;

  /// Finished, scored sessions, newest ten, returned oldest first.
  static List<int> lastTen(List<SessionSummary> sessions) => [
        for (final s in sessions)
          if (!s.isInProgress && s.score != null) s.score!,
      ].take(10).toList().reversed.toList();

  @override
  Widget build(BuildContext context) {
    final scores = lastTen(sessions);
    if (scores.isEmpty) return const SizedBox.shrink();
    return Container(
      height: 190,
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE6E9F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Only real scores get a slot, so a few bars spread across the card.
          for (var i = 0; i < scores.length; i++)
            Expanded(
              child: _Bar(score: scores[i], newest: i == scores.length - 1),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.score, required this.newest});

  final int score;
  final bool newest;

  @override
  Widget build(BuildContext context) {
    const minHeight = 28.0;
    return LayoutBuilder(
      builder: (context, box) {
        // One scale for every bar, leaving room for the newest one's label.
        final room = box.maxHeight - 30;
        final height =
            minHeight + (room - minHeight) * (score.clamp(0, 100) / 100);
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (newest) ...[
              Container(
                height: 24,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Pastels.ink,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  '$score',
                  style: AppTypography.brand(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
            Container(
              width: (box.maxWidth - 8).clamp(12.0, 30.0),
              height: height,
              decoration: BoxDecoration(
                color: newest ? AppColors.primary : Pastels.sky.fill,
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// One finished exam: score in a pastel circle, correct count, day and time.
class ExamRow extends StatelessWidget {
  const ExamRow({
    super.key,
    required this.session,
    required this.now,
    required this.waitingToUpload,
    required this.onTap,
  });

  final SessionSummary session;
  final DateTime now;
  final bool waitingToUpload;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final score = session.score ?? 0;
    final p = scorePastel(score);
    final at = (session.submittedAt ?? session.startedAt)?.toLocal();
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE6E9F0)),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration:
                    BoxDecoration(color: p.fill, shape: BoxShape.circle),
                child: Text(
                  '$score%',
                  style: AppTypography.brand(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: p.deep,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OneLineText(
                      HistoryCopy.correct(
                        session.correctCount ?? 0,
                        session.totalQuestions,
                      ),
                      style: AppTypography.brand(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Pastels.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    if (waitingToUpload)
                      Row(
                        children: [
                          const AppIcon(
                            HugeIcons.strokeRoundedCloudUpload,
                            size: 14,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: OneLineText(
                              HistoryCopy.waiting,
                              style: AppTypography.brand(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      )
                    else if (at != null)
                      OneLineText(
                        '${HistoryCopy.day(at, now)}, ${HistoryCopy.time(at)}',
                        style: AppTypography.brand(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Pastels.muted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Pastels.page,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE6E9F0)),
                ),
                child: const Center(
                  child: AppIcon(
                    HugeIcons.strokeRoundedArrowRight01,
                    size: 20,
                    strokeWidth: 2,
                    color: Pastels.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An unfinished exam on a subject's page, with a Continue pill.
class UnfinishedRow extends StatelessWidget {
  const UnfinishedRow({super.key, required this.session, required this.onTap});

  final SessionSummary session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const p = Pastels.lavender;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: p.fill,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          AppIcon(HugeIcons.strokeRoundedClock01, size: 22, color: p.deep),
          const SizedBox(width: 12),
          Expanded(
            child: OneLineText(
              HistoryCopy.notFinished,
              style: AppTypography.brand(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Pastels.ink,
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: FilledButton(
              onPressed: onTap,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              child: Text(
                HistoryCopy.continueLabel,
                style: AppTypography.brand(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A centred message with the cloud above it and an optional button.
class HistoryMessage extends StatelessWidget {
  const HistoryMessage({
    super.key,
    required this.pose,
    required this.text,
    this.line,
    this.button,
    this.onTap,
  });

  final CloudPose pose;
  final String text;

  /// A smaller second line, so neither line has to wrap (MOBILE-1).
  final String? line;
  final String? button;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        children: [
          CloudMascot(
            pose: pose,
            float: const AlwaysStoppedAnimation(0),
            width: 120,
            grounded: true,
          ),
          const SizedBox(height: 18),
          OneLineText(
            text,
            alignment: Alignment.center,
            style: AppTypography.brand(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Pastels.ink,
            ),
          ),
          if (line != null) ...[
            const SizedBox(height: 6),
            OneLineText(
              line!,
              alignment: Alignment.center,
              style: AppTypography.brand(fontSize: 14, color: Pastels.muted),
            ),
          ],
          if (button != null) ...[
            const SizedBox(height: 20),
            PillButton(label: button!, onPressed: onTap),
          ],
        ],
      ),
    );
  }
}
