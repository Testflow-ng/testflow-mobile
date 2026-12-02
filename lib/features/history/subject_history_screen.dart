import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/exam.dart';
import '../../core/offline/offline_exam.dart';
import '../../core/offline/offline_providers.dart';
import '../../core/providers/data_providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/cloud_mascot.dart';
import '../../shared/widgets/one_line_text.dart';
import '../../shared/widgets/round_back_button.dart';
import 'history_copy.dart';
import 'widgets/history_parts.dart';
import '../../shared/widgets/skeleton.dart';

/// One subject's exams, from GET /exam-sessions?subject=, page by page.
class SubjectHistoryScreen extends ConsumerWidget {
  const SubjectHistoryScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(subjectHistoryProvider(code));
    final pending = ref
        .watch(pendingOfflineSessionsProvider)
        .where((s) => s.subjectCode == code);
    final fetched = value.valueOrNull;
    final catalogue =
        ref.watch(subjectsProvider).valueOrNull?.value ?? const [];
    final title = catalogue
        .where((s) => s.code == code)
        .map((s) => s.displayTitle)
        .firstOrNull;

    return SubjectHistoryView(
      code: code,
      title: title,
      sessions: fetched == null ? null : [...pending, ...fetched.sessions],
      failed: value.hasError && fetched == null,
      hasMore: fetched?.hasMore ?? false,
      now: DateTime.now(),
      onBack: () => context.pop(),
      onRefresh: () => ref.refresh(subjectHistoryProvider(code).future),
      onRetry: () => ref.invalidate(subjectHistoryProvider(code)),
      onLoadMore: ref.read(subjectHistoryProvider(code).notifier).loadMore,
      onOpen: (s) => context.push(AppRoutes.examResult(s.id)),
      onContinue: (s) => context.push(AppRoutes.exam(s.id)),
    );
  }
}

/// What a subject's history looks like, from plain data.
class SubjectHistoryView extends StatelessWidget {
  const SubjectHistoryView({
    super.key,
    required this.code,
    required this.title,
    required this.sessions,
    required this.failed,
    required this.hasMore,
    required this.now,
    required this.onBack,
    required this.onRefresh,
    required this.onRetry,
    required this.onLoadMore,
    required this.onOpen,
    required this.onContinue,
    this.waitingToUpload = OfflineExam.owns,
  });

  final String code;
  final String? title;

  /// Newest first; null while the first page is on its way.
  final List<SessionSummary>? sessions;
  final bool failed;
  final bool hasMore;
  final DateTime now;
  final VoidCallback onBack;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;
  final ValueChanged<SessionSummary> onOpen;
  final ValueChanged<SessionSummary> onContinue;
  final bool Function(String id) waitingToUpload;

  @override
  Widget build(BuildContext context) {
    final list = sessions;
    final unfinished = [...?list?.where((s) => s.isInProgress)];
    final finished = [...?list?.where((s) => !s.isInProgress)];

    final children = <Widget>[
      Align(
        alignment: Alignment.centerLeft,
        child: RoundBackButton(onTap: onBack),
      ),
      const SizedBox(height: 18),
      if (title != null) ...[
        OneLineText(
          code,
          style: AppTypography.brand(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
      ],
      OneLineText(
        title ?? code,
        style: AppTypography.brand(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.8,
          color: Pastels.ink,
        ),
      ),
      const SizedBox(height: 20),
      for (final s in unfinished) ...[
        UnfinishedRow(session: s, onTap: () => onContinue(s)),
        const SizedBox(height: 12),
      ],
      if (list == null && failed)
        HistoryMessage(
          pose: CloudPose.sad,
          text: HistoryCopy.loadFailed,
          line: HistoryCopy.checkConnection,
          button: HistoryCopy.retry,
          onTap: onRetry,
        )
      else if (list == null)
        const SkeletonShimmer(
          child: Column(
            children: [
              Skeleton(height: 190, radius: 28),
              SizedBox(height: 28),
              SkeletonRow(circle: 56),
              SizedBox(height: 10),
              SkeletonRow(circle: 56),
              SizedBox(height: 10),
              SkeletonRow(circle: 56),
            ],
          ),
        )
      else if (finished.isEmpty && unfinished.isEmpty)
        const HistoryMessage(
          pose: CloudPose.think,
          text: HistoryCopy.emptySubject,
        )
      else ...[
        if (finished.any((s) => s.score != null)) ...[
          const HistorySection(HistoryCopy.lastTen),
          const SizedBox(height: 14),
          ScoresChart(sessions: finished),
          const SizedBox(height: 28),
        ],
        if (finished.isNotEmpty) ...[
          const HistorySection(HistoryCopy.yourExams),
          const SizedBox(height: 14),
        ],
        for (final s in finished)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ExamRow(
              session: s,
              now: now,
              waitingToUpload: waitingToUpload(s.id),
              onTap: () => onOpen(s),
            ),
          ),
        if (hasMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
      ],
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
            child: NotificationListener<ScrollNotification>(
              // Ask for the next page when the last screenful comes into view.
              onNotification: (scroll) {
                if (hasMore &&
                    scroll.metrics.pixels >=
                        scroll.metrics.maxScrollExtent - 600) {
                  onLoadMore();
                }
                return false;
              },
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                itemCount: children.length,
                itemBuilder: (_, i) => children[i],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
