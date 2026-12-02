import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/gamification/badges.dart';
import '../../core/gamification/xp.dart';
import '../../core/models/exam.dart';
import '../../core/providers/data_providers.dart';
import '../../core/providers/streak_provider.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/cloud_mascot.dart';
import '../../shared/widgets/one_line_text.dart';
import '../../shared/widgets/round_back_button.dart';
import '../../shared/widgets/skeleton.dart';
import '../history/widgets/history_parts.dart';
import '../home/widgets/stat_tiles.dart';
import 'progress_copy.dart';
import 'widgets/progress_parts.dart';

/// Reads the session list and streak and hands them to [ProgressView].
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(sessionsProvider);
    final sessions = value.valueOrNull?.value;
    return ProgressView(
      sessions: sessions,
      failed: value.hasError && sessions == null,
      streak: ref.watch(streakProvider),
      today: DateTime.now(),
      onBack: () => context.pop(),
      onRefresh: () => ref.read(sessionsProvider.notifier).refresh(),
    );
  }
}

/// What Progress looks like, from plain data.
class ProgressView extends StatelessWidget {
  const ProgressView({
    super.key,
    required this.sessions,
    required this.failed,
    required this.streak,
    required this.today,
    required this.onBack,
    required this.onRefresh,
  });

  /// Null while the first load is on its way.
  final List<SessionSummary>? sessions;
  final bool failed;
  final int streak;
  final DateTime today;
  final VoidCallback onBack;
  final Future<void> Function() onRefresh;

  /// Questions answered per local calendar day.
  static Map<DateTime, int> questionsByDay(List<SessionSummary> sessions) {
    final counts = <DateTime, int>{};
    for (final s in sessions) {
      final at = s.submittedAt?.toLocal();
      if (at == null || s.isInProgress) continue;
      final day = DateTime(at.year, at.month, at.day);
      counts[day] = (counts[day] ?? 0) + s.totalQuestions;
    }
    return counts;
  }

  /// The longest run of consecutive practice days in the fetched history.
  /// Used as a floor for the streak badges, never as the headline number.
  static int longestRun(List<SessionSummary> sessions) {
    final days = questionsByDay(sessions).keys.toList()..sort();
    if (days.isEmpty) return 0;
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      if (days[i].difference(days[i - 1]).inDays == 1) {
        run++;
        if (run > best) best = run;
      } else {
        run = 1;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final list = sessions;
    final children = <Widget>[
      Align(
        alignment: Alignment.centerLeft,
        child: RoundBackButton(onTap: onBack),
      ),
      const SizedBox(height: 18),
      Text(
        ProgressCopy.title,
        style: AppTypography.brand(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          letterSpacing: -1,
          height: 1.05,
          color: Pastels.ink,
        ),
      ),
      const SizedBox(height: 18),
    ];

    if (list == null && failed) {
      children.add(
        HistoryMessage(
          pose: CloudPose.sad,
          text: ProgressCopy.loadFailed,
          line: ProgressCopy.checkConnection,
          button: ProgressCopy.retry,
          onTap: onRefresh,
        ),
      );
    } else if (list == null) {
      children.add(
        const SkeletonShimmer(
          child: Column(
            children: [
              Skeleton(height: 200, radius: 30),
              SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: Skeleton(height: 150, radius: 26)),
                  SizedBox(width: 12),
                  Expanded(child: Skeleton(height: 150, radius: 26)),
                ],
              ),
              SizedBox(height: 28),
              Skeleton(height: 260, radius: 28),
            ],
          ),
        ),
      );
    } else {
      final done =
          list.where((s) => !s.isInProgress && s.score != null).toList();
      final xp = Xp.forSessions(list);
      final longest = longestRun(done);
      final badges = Badges.evaluate(
        sessions: list,
        currentStreak: streak,
        longestStreak: longest > streak ? longest : streak,
      );
      final earned = badges.where((b) => b.earned).length;
      final correct = done.fold(0, (sum, s) => sum + (s.correctCount ?? 0));

      children.addAll([
        LevelHero(
          level: Xp.levelFor(xp),
          progress: Xp.progressWithin(xp),
          xpToNext: Xp.xpUntilNextLevel(xp),
          totalXp: xp,
          streak: streak,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: StatTile(
                pastel: Pastels.mint,
                object: 'assets/images/objects/books.webp',
                label: ProgressCopy.correctAnswers,
                value: '$correct',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                pastel: Pastels.butter,
                object: 'assets/images/objects/trophy.webp',
                label: ProgressCopy.badgesEarned,
                value: ProgressCopy.outOf(earned, badges.length),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const HistorySection(ProgressCopy.thisMonth),
        const SizedBox(height: 14),
        MonthDots(questionsByDay: questionsByDay(list), today: today),
        const SizedBox(height: 28),
        Row(
          children: [
            const Expanded(child: HistorySection(ProgressCopy.badges)),
            OneLineText(
              ProgressCopy.outOf(earned, badges.length),
              style: AppTypography.brand(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Pastels.muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        BadgeGrid(badges: badges),
        if (done.isEmpty) ...[
          const SizedBox(height: 20),
          OneLineText(
            ProgressCopy.empty,
            alignment: Alignment.center,
            style: AppTypography.brand(fontSize: 14, color: Pastels.muted),
          ),
        ],
      ]);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Pastels.page,
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: onRefresh,
            color: AppColors.primary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                28 + MediaQuery.paddingOf(context).bottom,
              ),
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
