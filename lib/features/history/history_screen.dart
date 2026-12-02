import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/exam.dart';
import '../../core/offline/offline_providers.dart';
import '../../core/providers/data_providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/cloud_mascot.dart';
import '../home/widgets/hero_card.dart';
import '../home/widgets/stat_tiles.dart';
import '../home/widgets/subject_cards.dart';
import '../main/widgets/app_nav_bar.dart';
import 'history_copy.dart';
import 'widgets/history_parts.dart';
import '../../shared/widgets/skeleton.dart';

/// One subject the student has sat, for History's cards.
class SubjectDone {
  const SubjectDone({
    required this.code,
    required this.attempts,
    required this.average,
    required this.best,
  });

  final String code;
  final int attempts;
  final int average;
  final int best;

  /// The server's per-subject stats, plus any finished exam still waiting to
  /// upload, so an offline exam shows up straight away.
  static List<SubjectDone> from(
    List<SubjectStats> stats,
    List<SessionSummary> pending,
  ) {
    final byCode = <String, SubjectDone>{
      for (final s in stats)
        if (s.attempts > 0)
          s.subjectCode: SubjectDone(
            code: s.subjectCode,
            attempts: s.attempts,
            average: s.averageScore,
            best: s.bestScore,
          ),
    };
    for (final p in pending) {
      final score = p.score;
      if (p.isInProgress || score == null) continue;
      final had = byCode[p.subjectCode];
      byCode[p.subjectCode] = had == null
          ? SubjectDone(
              code: p.subjectCode,
              attempts: 1,
              average: score,
              best: score,
            )
          : SubjectDone(
              code: had.code,
              attempts: had.attempts + 1,
              average:
                  ((had.average * had.attempts + score) / (had.attempts + 1))
                      .round(),
              best: score > had.best ? score : had.best,
            );
    }
    return byCode.values.toList();
  }
}

/// Reads History's data from the providers and hands it to [HistoryView].
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    await Future.wait([
      ref.read(statsProvider.notifier).refresh(),
      ref.read(sessionsProvider.notifier).refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsValue = ref.watch(statsProvider);
    final stats = statsValue.valueOrNull?.value;
    final sessions = ref.watch(sessionsProvider).valueOrNull?.value ?? const [];
    final pending = ref.watch(pendingOfflineSessionsProvider);
    final catalogue =
        ref.watch(subjectsProvider).valueOrNull?.value ?? const [];
    final open = ref.watch(openOfflineSessionProvider) ??
        sessions.where((s) => s.isInProgress).firstOrNull;

    return HistoryView(
      subjects:
          stats == null ? null : SubjectDone.from(stats.perSubject, pending),
      failed: statsValue.hasError && stats == null,
      examsTaken: (stats?.totalExams ?? 0) +
          pending.where((p) => !p.isInProgress).length,
      bestScore: stats?.bestScore ?? 0,
      titles: {
        for (final s in catalogue)
          if (s.displayTitle != null) s.code: s.displayTitle!,
      },
      unfinished: open,
      onRefresh: () => _refresh(ref),
      onRetry: () => _refresh(ref),
      onSubject: (code) => context.push(AppRoutes.subjectHistory(code)),
      onContinue: (s) => context.push(AppRoutes.exam(s.id)),
      onStart: () => context.go(AppRoutes.practice),
    );
  }
}

/// What History looks like, from plain data. Holds no app state.
class HistoryView extends StatelessWidget {
  const HistoryView({
    super.key,
    required this.subjects,
    required this.failed,
    required this.examsTaken,
    required this.bestScore,
    required this.titles,
    required this.unfinished,
    required this.onRefresh,
    required this.onRetry,
    required this.onSubject,
    required this.onContinue,
    required this.onStart,
  });

  /// Subjects sat so far; null while the first load is on its way.
  final List<SubjectDone>? subjects;
  final bool failed;
  final int examsTaken;
  final int bestScore;

  /// Course names by code, from the catalogue.
  final Map<String, String> titles;
  final SessionSummary? unfinished;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final ValueChanged<String> onSubject;
  final ValueChanged<SessionSummary> onContinue;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final list = subjects;
    final open = unfinished;

    final children = <Widget>[
      Text(
        HistoryCopy.title,
        style: AppTypography.brand(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          letterSpacing: -1,
          height: 1.05,
          color: Pastels.ink,
        ),
      ),
      const SizedBox(height: 18),
      if (open != null) ...[
        HeroCard(
          title: HistoryCopy.finishTitle(open.subjectCode),
          line: HistoryCopy.finishLine,
          button: HistoryCopy.continueLabel,
          onTap: () => onContinue(open),
        ),
        const SizedBox(height: 14),
      ],
      if (list == null && !failed)
        const SkeletonShimmer(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: Skeleton(height: 150, radius: 26)),
                  SizedBox(width: 12),
                  Expanded(child: Skeleton(height: 150, radius: 26)),
                ],
              ),
              SizedBox(height: 28),
              Skeleton(height: 168, radius: 28),
              SizedBox(height: 12),
              Skeleton(height: 168, radius: 28),
            ],
          ),
        )
      else if (list != null && list.isNotEmpty) ...[
        Row(
          children: [
            Expanded(
              child: StatTile(
                pastel: Pastels.mint,
                object: 'assets/images/objects/books.webp',
                label: HistoryCopy.examsTaken,
                value: '$examsTaken',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                pastel: Pastels.butter,
                object: 'assets/images/objects/trophy.webp',
                label: HistoryCopy.bestScore,
                value: '$bestScore%',
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const HistorySection(HistoryCopy.subjectsDone),
        const SizedBox(height: 14),
        for (var i = 0; i < list.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          SubjectCard(
            pastel: Pastels.at(i),
            code: list[i].code,
            title: titles[list[i].code],
            badge: HistoryCopy.best(list[i].best),
            badgeIcon: HugeIcons.strokeRoundedAward01,
            footer: HistoryCopy.examsAverage(
              list[i].attempts,
              list[i].average,
            ),
            onTap: () => onSubject(list[i].code),
          ),
        ],
      ],
      if (list == null && failed)
        HistoryMessage(
          pose: CloudPose.sad,
          text: HistoryCopy.loadFailed,
          line: HistoryCopy.checkConnection,
          button: HistoryCopy.retry,
          onTap: onRetry,
        )
      else if (list != null && list.isEmpty)
        HistoryMessage(
          pose: CloudPose.think,
          text: HistoryCopy.empty,
          line: HistoryCopy.emptyLine,
          button: HistoryCopy.startPractising,
          onTap: onStart,
        ),
    ];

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
                24,
                20,
                24 + AppNavBar.reservedFor(context),
              ),
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
