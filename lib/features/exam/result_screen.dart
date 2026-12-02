import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/exam.dart';
import '../../core/offline/offline_providers.dart';
import '../../core/providers/review_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/choice_pill.dart';
import '../../shared/widgets/cloud_mascot.dart';
import '../../shared/widgets/one_line_text.dart';
import '../../shared/widgets/skeleton.dart';
import '../exam/widgets/exam_parts.dart' show RoundTool;
import '../history/widgets/history_parts.dart';
import 'result_copy.dart';
import 'widgets/result_parts.dart';

final _resultProvider =
    FutureProvider.autoDispose.family<ExamResult, String>((ref, id) {
  return ref.watch(examEngineProvider).getResult(id);
});

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  bool _askedForReview = false;

  /// The store rating prompt, once, and only after a good result. The phone
  /// allows very few of these a year, so each is spent on a pleased moment.
  void _maybeAskForReview(int score) {
    if (_askedForReview) return;
    _askedForReview = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(reviewProvider.notifier).maybeAskAfterResult(score: score);
    });
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.sessionId;
    final value = ref.watch(_resultProvider(id));
    final data = value.valueOrNull;
    if (data != null) _maybeAskForReview(data.score);
    return ResultView(
      result: data,
      failed: value.hasError && data == null,
      onRetry: () => ref.invalidate(_resultProvider(id)),
      onHome: () => context.go(AppRoutes.home),
    );
  }
}

/// What the result page looks like, from plain data.
class ResultView extends StatefulWidget {
  const ResultView({
    super.key,
    required this.result,
    required this.failed,
    required this.onRetry,
    required this.onHome,
  });

  /// Null while it's still loading.
  final ExamResult? result;
  final bool failed;
  final VoidCallback onRetry;
  final VoidCallback onHome;

  @override
  State<ResultView> createState() => _ResultViewState();
}

class _ResultViewState extends State<ResultView> {
  Outcome? _filter;

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final children = <Widget>[
      Align(
        alignment: Alignment.centerLeft,
        child: RoundTool(
          icon: HugeIcons.strokeRoundedCancel01,
          label: ResultCopy.close,
          size: 44,
          onTap: widget.onHome,
        ),
      ),
      const SizedBox(height: 16),
    ];

    if (r == null && widget.failed) {
      children.add(
        HistoryMessage(
          pose: CloudPose.sad,
          text: ResultCopy.loadFailed,
          line: ResultCopy.checkConnection,
          button: ResultCopy.retry,
          onTap: widget.onRetry,
        ),
      );
    } else if (r == null) {
      children.add(
        const SkeletonShimmer(
          child: Column(
            children: [
              Skeleton(height: 290, radius: 30),
              SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: Skeleton(height: 84, radius: 22)),
                  SizedBox(width: 10),
                  Expanded(child: Skeleton(height: 84, radius: 22)),
                  SizedBox(width: 10),
                  Expanded(child: Skeleton(height: 84, radius: 22)),
                ],
              ),
              SizedBox(height: 28),
              Skeleton(height: 220, radius: 26),
            ],
          ),
        ),
      );
    } else {
      final shown = _filter == null
          ? r.questions
          : r.questions.where((q) => outcomeOf(q) == _filter).toList();
      children.addAll([
        ScoreHero(result: r),
        const SizedBox(height: 14),
        OutcomeTiles(questions: r.questions),
        const SizedBox(height: 28),
        const HistorySection(ResultCopy.review),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (o, label) in [
              (null, ResultCopy.all),
              (Outcome.wrong, ResultCopy.wrong),
              (Outcome.skipped, ResultCopy.skipped),
              (Outcome.correct, ResultCopy.correct),
            ])
              ChoicePill(
                label: label,
                selected: _filter == o,
                onTap: () => setState(() => _filter = o),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: OneLineText(
              ResultCopy.noneHere,
              alignment: Alignment.center,
              style: AppTypography.brand(fontSize: 15, color: Pastels.muted),
            ),
          ),
        for (final q in shown) ...[
          ReviewCard(question: q),
          const SizedBox(height: 12),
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
          child: ListView.builder(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              28 + MediaQuery.paddingOf(context).bottom,
            ),
            itemCount: children.length,
            itemBuilder: (_, i) => children[i],
          ),
        ),
      ),
    );
  }
}
