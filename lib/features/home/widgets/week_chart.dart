import 'package:flutter/material.dart';

import '../../../core/models/exam.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/one_line_text.dart';
import '../home_copy.dart';

/// Exams finished each day this week, Monday to Sunday, as rounded pill bars
/// (reference 2). Today is blue and shows its count.
class WeekChart extends StatelessWidget {
  const WeekChart({super.key, required this.sessions, required this.today});

  final List<SessionSummary> sessions;
  final DateTime today;

  /// Exams per weekday (index 0 is Monday) in the week that holds [today].
  static List<int> countsFor(List<SessionSummary> sessions, DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    final monday = day.subtract(Duration(days: day.weekday - 1));
    final counts = List<int>.filled(7, 0);
    for (final s in sessions) {
      final at = s.submittedAt?.toLocal();
      if (at == null || s.isInProgress) continue;
      final index =
          DateTime(at.year, at.month, at.day).difference(monday).inDays;
      if (index >= 0 && index < 7) counts[index]++;
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    final counts = countsFor(sessions, today);
    final most = counts.fold(0, (a, b) => a > b ? a : b);
    final todayIndex = today.weekday - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE6E9F0)),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: _Bar(
                      count: counts[i],
                      share: most == 0 ? 0 : counts[i] / most,
                      isToday: i == todayIndex,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Text(
                      HomeCopy.days[i],
                      style: AppTypography.brand(
                        fontSize: 13,
                        fontWeight:
                            i == todayIndex ? FontWeight.w800 : FontWeight.w600,
                        color:
                            i == todayIndex ? AppColors.primary : Pastels.muted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (most == 0) ...[
            const SizedBox(height: 12),
            OneLineText(
              HomeCopy.emptyWeek,
              alignment: Alignment.center,
              style: AppTypography.brand(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Pastels.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.count, required this.share, required this.isToday});

  final int count;
  final double share;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    const minHeight = 28.0;
    return LayoutBuilder(
      builder: (context, box) {
        final bubble = isToday && count > 0;
        final room = box.maxHeight - (bubble ? 30 : 0);
        final height = minHeight + (room - minHeight) * share;
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (bubble) ...[
              Container(
                height: 24,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Pastels.ink,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  '$count',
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
              width: 30,
              height: height,
              decoration: BoxDecoration(
                color: isToday
                    ? AppColors.primary
                    : count > 0
                        ? Pastels.sky.fill
                        : const Color(0xFFF0F2F6),
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ],
        );
      },
    );
  }
}
