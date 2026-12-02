import 'package:flutter/material.dart';

import '../../../core/gamification/badges.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/cloud_mascot.dart';
import '../../../shared/widgets/one_line_text.dart';
import '../progress_copy.dart';

/// The sky card at the top: level, XP bar, total XP and streak, with the
/// celebrating cloud standing on the right.
class LevelHero extends StatelessWidget {
  const LevelHero({
    super.key,
    required this.level,
    required this.progress,
    required this.xpToNext,
    required this.totalXp,
    required this.streak,
  });

  final int level;
  final double progress;
  final int xpToNext;
  final int totalXp;
  final int streak;

  @override
  Widget build(BuildContext context) {
    const p = Pastels.sky;
    return LayoutBuilder(
      builder: (context, box) {
        final mascot = (box.maxWidth * 0.32).clamp(96.0, 132.0);
        return Container(
          height: 200,
          decoration: BoxDecoration(
            color: p.fill,
            borderRadius: BorderRadius.circular(30),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                right: 8,
                bottom: 12,
                child: CloudMascot(
                  pose: CloudPose.celebrate,
                  float: const AlwaysStoppedAnimation(0),
                  width: mascot,
                  grounded: true,
                ),
              ),
              Positioned(
                left: 22,
                top: 22,
                right: mascot + 14,
                bottom: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OneLineText(
                      ProgressCopy.level(level),
                      style: AppTypography.brand(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8,
                        color: Pastels.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        minHeight: 12,
                        backgroundColor: Colors.white,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    OneLineText(
                      ProgressCopy.xpToNext(xpToNext, level + 1),
                      style: AppTypography.brand(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.deep,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Flexible(
                          child: _Chip(
                            icon: HugeIcons.strokeRoundedFire,
                            iconColor: const Color(0xFFF97316),
                            text: ProgressCopy.streak(streak),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: _Chip(
                            icon: HugeIcons.strokeRoundedStar,
                            iconColor: const Color(0xFFEAB308),
                            text: ProgressCopy.totalXp(totalXp),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(
      {required this.icon, required this.iconColor, required this.text});

  final List<List<dynamic>> icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(icon, size: 15, color: iconColor),
          const SizedBox(width: 5),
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

/// The last five weeks as rounded dots, Monday first. Days with practice are
/// blue (darker when busier), today has a ring, days still to come are empty.
class MonthDots extends StatelessWidget {
  const MonthDots(
      {super.key, required this.questionsByDay, required this.today});

  /// Questions answered per local calendar day (midnight keys).
  final Map<DateTime, int> questionsByDay;
  final DateTime today;

  static const weeks = 5;

  /// The 35 days shown, Monday of four weeks ago through this Sunday.
  static List<DateTime> daysFor(DateTime today) {
    final d = DateTime(today.year, today.month, today.day);
    final monday = d.subtract(Duration(days: d.weekday - 1));
    final start = monday.subtract(const Duration(days: 7 * (weeks - 1)));
    return [
      for (var i = 0; i < weeks * 7; i++)
        DateTime(start.year, start.month, start.day + i),
    ];
  }

  /// Days in [today]'s calendar month with at least one exam.
  static int activeThisMonth(Map<DateTime, int> byDay, DateTime today) => byDay
      .entries
      .where((e) =>
          e.value > 0 && e.key.year == today.year && e.key.month == today.month)
      .length;

  @override
  Widget build(BuildContext context) {
    final days = daysFor(today);
    final now = DateTime(today.year, today.month, today.day);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE6E9F0)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (final d in ProgressCopy.days)
                Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: AppTypography.brand(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Pastels.muted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (var w = 0; w < weeks; w++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Center(
                        child: _Dot(
                          count: questionsByDay[days[w * 7 + i]] ?? 0,
                          isToday: days[w * 7 + i] == now,
                          isFuture: days[w * 7 + i].isAfter(now),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          OneLineText(
            ProgressCopy.daysThisMonth(activeThisMonth(questionsByDay, today)),
            alignment: Alignment.center,
            style: AppTypography.brand(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Pastels.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(
      {required this.count, required this.isToday, required this.isFuture});

  final int count;
  final bool isToday;
  final bool isFuture;

  @override
  Widget build(BuildContext context) {
    final color = isFuture
        ? Colors.transparent
        : count == 0
            ? const Color(0xFFEEF1F6)
            : count < 20
                ? Pastels.sky.fill
                : count < 40
                    ? AppColors.primary.withValues(alpha: 0.55)
                    : AppColors.primary;
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: isToday
            ? Border.all(color: AppColors.primary, width: 2.5)
            : isFuture
                ? Border.all(color: const Color(0xFFEEF1F6))
                : null,
      ),
    );
  }
}

/// Badges two to a row. Earned ones are in colour with a tick chip; locked
/// ones are grey with how far along they are.
class BadgeGrid extends StatelessWidget {
  const BadgeGrid({super.key, required this.badges});

  final List<EarnedBadge> badges;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < badges.length; i += 2) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                  child: BadgeCard(badge: badges[i], pastel: Pastels.at(i))),
              const SizedBox(width: 12),
              Expanded(
                child: i + 1 < badges.length
                    ? BadgeCard(badge: badges[i + 1], pastel: Pastels.at(i + 1))
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < badges.length) rows.add(const SizedBox(height: 12));
    }
    return Column(children: rows);
  }
}

class BadgeCard extends StatelessWidget {
  const BadgeCard({super.key, required this.badge, required this.pastel});

  final EarnedBadge badge;
  final Pastel pastel;

  @override
  Widget build(BuildContext context) {
    final earned = badge.earned;
    final fill = earned ? pastel.fill : Colors.white;
    final deep = earned ? pastel.deep : Pastels.muted;
    return Semantics(
      label:
          '${badge.def.name}. ${earned ? ProgressCopy.earned : badge.def.requirement}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(24),
          border: earned ? null : Border.all(color: const Color(0xFFE6E9F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: earned ? Colors.white : const Color(0xFFF0F2F6),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: AppIcon(badge.def.icon, size: 22, color: deep),
                  ),
                ),
                const Spacer(),
                if (earned)
                  Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: AppIcon(
                        HugeIcons.strokeRoundedTick02,
                        size: 15,
                        strokeWidth: 2.4,
                        color: pastel.deep,
                      ),
                    ),
                  )
                else
                  const AppIcon(
                    HugeIcons.strokeRoundedLockKey,
                    size: 18,
                    color: Color(0xFFB4BCCB),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            OneLineText(
              badge.def.name,
              style: AppTypography.brand(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: earned ? Pastels.ink : const Color(0xFF8A93A6),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              earned ? badge.def.earnedBlurb : badge.def.requirement,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.brand(
                fontSize: 12,
                height: 1.3,
                color: earned ? deep : Pastels.muted,
              ),
            ),
            if (!earned && badge.progress != null) ...[
              const Spacer(),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: badge.progress!,
                  minHeight: 6,
                  backgroundColor: const Color(0xFFEEF1F6),
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 5),
              OneLineText(
                badge.progressLabel ?? '',
                style: AppTypography.brand(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Pastels.muted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
