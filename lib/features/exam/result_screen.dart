import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/exam.dart';
import '../../core/offline/offline_exam.dart';
import '../../core/offline/offline_providers.dart';
import '../../core/providers/review_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/widgets.dart';
import 'widgets/result_question_card.dart';

final _resultProvider =
    FutureProvider.autoDispose.family<ExamResult, String>((ref, id) {
  return ref.watch(examEngineProvider).getResult(id);
});

class ResultScreen extends ConsumerStatefulWidget {
  final String sessionId;

  const ResultScreen({super.key, required this.sessionId});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  bool _askedForReview = false;

  /// The rating prompt, once the result is on screen and only if it is a good
  /// one. See [ReviewNotifier] for the rules — the short version is that the
  /// OS allows very few of these per year, so each one is spent on a moment
  /// the student is pleased rather than on launch.
  void _maybeAskForReview(int score) {
    if (_askedForReview) return;
    _askedForReview = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(reviewProvider.notifier).maybeAskAfterResult(score: score);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessionId = widget.sessionId;
    final result = ref.watch(_resultProvider(sessionId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Result'),
        leading: IconButton(
          icon: const Icon(AppIcons.close),
          onPressed: () => context.go(AppRoutes.home),
        ),
      ),
      body: AsyncView(
        loadingLabel: 'Marking your paper',
        value: result,
        onRetry: () => ref.invalidate(_resultProvider(sessionId)),
        builder: (data) {
          _maybeAskForReview(data.score);
          return _ResultBody(
            result: data,
            // A paper marked on the phone has not reached the account yet, and
            // the student should hear that from the screen rather than notice
            // it missing from the website later.
            waitingToSync: OfflineExam.owns(sessionId) &&
                ref
                    .watch(pendingOfflineSessionsProvider)
                    .any((s) => s.id == sessionId),
          );
        },
      ),
    );
  }
}

class _ResultBody extends StatelessWidget {
  final ExamResult result;
  final bool waitingToSync;

  const _ResultBody({required this.result, this.waitingToSync = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(AppDimens.screenPadding),
      children: [
        _ScoreHero(result: result),
        if (waitingToSync) ...[
          const SizedBox(height: AppDimens.space4),
          const _PendingSyncNote(),
        ],
        const SizedBox(height: AppDimens.space6),
        Text('Review', style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppDimens.space4),
        for (final question in result.questions) ...[
          ResultQuestionCard(question: question),
          const SizedBox(height: AppDimens.space3),
        ],
        const SizedBox(height: AppDimens.space4),
        AppButton(
          label: 'Back to Home',
          isFullWidth: true,
          onPressed: () => context.go(AppRoutes.home),
        ),
        const SizedBox(height: AppDimens.space6),
      ],
    );
  }
}

/// The score card, on a cropped panel of ruled paper.
///
/// The result is the one screen a student stops and reads, and it was a white
/// card on a white page. The panel is the same surface as the welcome hero and
/// the profile cover, clipped so the turned corner hangs off the top right —
/// enough texture to make the card feel like an object without putting
/// anything behind the number that has to be read.
class _HeroShell extends StatelessWidget {
  final Widget child;

  const _HeroShell({required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              // Faint. This is a texture, not a background: at full strength
              // the ruled lines run straight through the percentage.
              opacity: isDark ? 0.5 : 0.10,
              child: BookletPanel(
                fadeBottom: false,
                color: isDark ? AppColors.surfaceDark : AppColors.primary,
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppDimens.space6),
            decoration: BoxDecoration(
              color: (isDark ? AppColors.surfaceDark : AppColors.surfaceLight)
                  .withOpacity(isDark ? 0.88 : 0.90),
              borderRadius: BorderRadius.circular(AppDimens.radiusLg),
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// Said plainly, because the alternative is a student checking the website and
/// concluding the app lost their paper.
class _PendingSyncNote extends StatelessWidget {
  const _PendingSyncNote();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppDimens.space3),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: Row(
        children: [
          Icon(
            AppIcons.syncing,
            size: AppDimens.iconSm,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: AppDimens.space3),
          Expanded(
            child: Text(
              'Marked on this phone. It goes onto your account, the '
              'leaderboard and your stats as soon as you are back online.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreHero extends StatelessWidget {
  final ExamResult result;

  const _ScoreHero({required this.result});

  Color get _scoreColor {
    if (result.score >= 70) return AppColors.success;
    if (result.score >= 50) return AppColors.warning;
    return AppColors.danger;
  }

  /// Flo reacts to the actual score. This is the one screen in the app where
  /// the mascot is carrying information rather than filling space, so the
  /// bands are deliberate and the verdict is stated in words beside it — a
  /// student who cannot see the drawing still gets the read.
  ///
  /// Nothing here celebrates a fail and nothing here mourns a pass. A mascot
  /// that grieves over 48% is telling a sixteen-year-old their morning is a
  /// tragedy; one that throws confetti at 51% is lying to them.
  (FloState, String, String) get _verdict {
    if (result.score >= 85) {
      return (
        FloState.celebration,
        'Outstanding',
        'That is exam-day form. Keep this subject warm.',
      );
    }
    if (result.score >= 70) {
      return (
        FloState.success,
        'Strong pass',
        'Comfortably above the line. Push the weak topics next.',
      );
    }
    if (result.score >= 50) {
      return (
        FloState.happy,
        'You passed',
        'A pass with room in it. The review below is where the marks are.',
      );
    }
    if (result.score >= 35) {
      return (
        FloState.thinking,
        'Nearly there',
        'Close enough to fix. Work the questions you missed, not the whole syllabus.',
      );
    }
    return (
      FloState.sad,
      'This one got away',
      'One paper is not a verdict. Take the review, then run it again.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _HeroShell(
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: result.score / 100),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => SizedBox(
              width: 128,
              height: 128,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: value,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    color: _scoreColor,
                    backgroundColor:
                        theme.colorScheme.onSurface.withOpacity(0.08),
                  ),
                  Center(
                    child: Text(
                      '${(value * 100).round()}%',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppDimens.space5),
          Text(
            result.subjectCode,
            style: theme.textTheme.labelMedium,
          ),
          const SizedBox(height: AppDimens.space1),
          Text(
            '${result.correctCount} of ${result.totalQuestions} correct',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppDimens.space5),
          _Verdict(verdict: _verdict, color: _scoreColor),
        ],
      ),
    );
  }
}

/// Flo and the verdict, side by side under the score.
///
/// A row rather than another stacked block: the ring is already the centre of
/// this card, and a second centred element below it starts a competing column.
/// Flo at 76 sits at roughly the height of the two lines of text beside it,
/// which is what keeps the pair reading as one object.
class _Verdict extends StatelessWidget {
  final (FloState, String, String) verdict;
  final Color color;

  const _Verdict({required this.verdict, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (state, headline, body) = verdict;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flo(state: state, size: 76, color: color, interactive: true),
        const SizedBox(width: AppDimens.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                headline,
                style: theme.textTheme.titleLarge?.copyWith(color: color),
              ),
              const SizedBox(height: 2),
              Text(body, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
