import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/api/api_exception.dart';
import '../../core/models/exam.dart';
import '../../core/offline/offline_providers.dart';
import '../../core/offline/offline_sync.dart';
import '../../core/providers/app_providers.dart';
import '../../core/providers/streak_provider.dart';
import '../../core/providers/data_providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/cloud_mascot.dart';
import '../../shared/widgets/skeleton.dart';
import '../history/widgets/history_parts.dart';
import 'exam_copy.dart';
import 'widgets/calculator_sheet.dart';
import 'widgets/exam_parts.dart';
import 'widgets/exam_sheets.dart';

class ExamScreen extends ConsumerStatefulWidget {
  final String sessionId;

  const ExamScreen({super.key, required this.sessionId});

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen>
    with WidgetsBindingObserver {
  static const _textScales = [1.0, 1.15, 1.3];

  ExamSession? _session;
  List<ExamQuestion> _questions = [];
  int _currentIndex = 0;
  int _secondsLeft = 0;
  int _strikes = 0;
  int _textScaleIndex = 0;
  Timer? _ticker;
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _timeUp = false;
  bool _showStrike = false;
  Timer? _strikeTimer;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _strikeTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && !_isSubmitting) {
      _handleFocusLost();
    }
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final session =
          await ref.read(examEngineProvider).getSession(widget.sessionId);
      if (!mounted) return;
      if (!session.isInProgress) {
        context.pushReplacement(AppRoutes.examResult(session.id));
        return;
      }
      setState(() {
        _session = session;
        _questions = session.questions;
        _secondsLeft = session.remainingSeconds;
        _isLoading = false;
        _currentIndex = _firstUnanswered(session.questions);
      });
      _startTicker();
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadError = e.message;
        });
      }
    }
  }

  int _firstUnanswered(List<ExamQuestion> questions) {
    final index = questions.indexWhere((q) => q.selectedOption == null);
    return index == -1 ? 0 : index;
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft <= 1) {
        _ticker?.cancel();
        _submit(auto: true);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  Future<void> _handleFocusLost() async {
    try {
      final result =
          await ref.read(examEngineProvider).recordStrike(widget.sessionId);
      if (!mounted) return;
      _strikes = result.strikes;
      if (result.status == 'submitted') {
        _goToResult();
      } else {
        // A coral banner for a few seconds, then it gets out of the way.
        setState(() => _showStrike = true);
        _strikeTimer?.cancel();
        _strikeTimer = Timer(const Duration(seconds: 5), () {
          if (mounted) setState(() => _showStrike = false);
        });
      }
    } catch (_) {
      // Strike recording is best-effort; the server enforces the rule.
    }
  }

  Future<void> _selectOption(int optionIndex) async {
    HapticFeedback.selectionClick();
    final question = _questions[_currentIndex];
    setState(() {
      _questions[_currentIndex] =
          question.copyWith(selectedOption: optionIndex);
    });
    try {
      await ref.read(examEngineProvider).saveAnswer(
            widget.sessionId,
            questionIndex: _currentIndex,
            selectedOption: optionIndex,
          );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'SESSION_EXPIRED' || e.code == 'SESSION_CLOSED') {
        _goToResult();
        return;
      }
      setState(() {
        _questions[_currentIndex] = question;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(ExamCopy.saveFailed),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _clearAnswer() async {
    final question = _questions[_currentIndex];
    if (question.selectedOption == null) return;
    setState(() {
      _questions[_currentIndex] = question.copyWith(selectedOption: null);
    });
    try {
      await ref.read(examEngineProvider).saveAnswer(
            widget.sessionId,
            questionIndex: _currentIndex,
            clearSelection: true,
          );
    } catch (_) {
      if (mounted) {
        setState(() => _questions[_currentIndex] = question);
      }
    }
  }

  void _cycleTextSize() {
    setState(() {
      _textScaleIndex = (_textScaleIndex + 1) % _textScales.length;
    });
  }

  void _showRules() => showExamSheet<void>(context, const RulesSheet());

  Future<void> _toggleMarked() async {
    final question = _questions[_currentIndex];
    final next = !question.markedForReview;
    setState(() {
      _questions[_currentIndex] = question.copyWith(markedForReview: next);
    });
    try {
      await ref.read(examEngineProvider).saveAnswer(
            widget.sessionId,
            questionIndex: _currentIndex,
            markedForReview: next,
          );
    } catch (_) {
      if (mounted) {
        setState(() => _questions[_currentIndex] = question);
      }
    }
  }

  Future<void> _confirmSubmit() async {
    if (_isSubmitting) return;
    final choice = await showExamSheet<SubmitChoice>(
      context,
      SubmitSheet(
        answered: _questions.where((q) => q.selectedOption != null).length,
        skipped: _questions.where((q) => q.selectedOption == null).length,
        marked: _questions.where((q) => q.markedForReview).length,
        secondsLeft: _secondsLeft,
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case SubmitChoice.submit:
        _submit();
      case SubmitChoice.goToSkipped:
        _goTo(_firstUnanswered(_questions));
      case null:
        break;
    }
  }

  Future<void> _submit({bool auto = false}) async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _timeUp = auto;
    });
    _ticker?.cancel();

    try {
      await ref.read(examEngineProvider).submit(widget.sessionId);
      if (!mounted) return;
      _goToResult();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      if (!auto) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        _goToResult();
      }
    }
  }

  void _goToResult() {
    // Refresh rather than invalidate: invalidating drops the cached list and
    // sends the History tab back to a skeleton, when the honest thing is to
    // keep showing what is there and slot the new attempt in behind.
    ref.read(sessionsProvider.notifier).refresh();
    ref.read(statsProvider.notifier).refresh();
    // Today's goal is done, so tonight's reminders are cancelled. Nagging
    // someone who already sat a paper is how an app gets muted.
    ref.read(notificationsProvider.notifier).markPracticedToday();
    // The streak is counted on the device so it survives a dead connection.
    ref.read(streakProvider.notifier).recordPracticeToday();
    // An offline paper is now sitting in the outbox. Count it, and try to send
    // it straight away in case the connection is fine and it was the server
    // that was unreachable.
    if (ref.read(examEngineProvider).isLocal(widget.sessionId)) {
      ref.read(offlineSyncProvider.notifier)
        ..refreshPending()
        ..flush();
    }
    context.pushReplacement(AppRoutes.examResult(widget.sessionId));
  }

  void _goTo(int index) {
    if (index < 0 || index >= _questions.length) return;
    setState(() => _currentIndex = index);
  }

  Future<void> _showPalette() async {
    final picked = await showExamSheet<int>(
      context,
      PaletteSheet(
        questions: _questions,
        currentIndex: _currentIndex,
        onSubmit: _confirmSubmit,
      ),
    );
    if (picked != null && mounted) _goTo(picked);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _loadError != null) {
      return ExamLoadView(failed: _loadError != null, onRetry: _load);
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmSubmit();
      },
      child: ExamView(
        subjectCode: _session?.subjectCode ?? '',
        questions: _questions,
        currentIndex: _currentIndex,
        secondsLeft: _secondsLeft,
        textScale: _textScales[_textScaleIndex],
        busy: _isSubmitting,
        timeUp: _timeUp,
        strikes: _showStrike ? _strikes : 0,
        onSelect: _selectOption,
        onClear: _clearAnswer,
        onPrevious: () => _goTo(_currentIndex - 1),
        onNext: () => _goTo(_currentIndex + 1),
        onMark: _toggleMarked,
        onPalette: _showPalette,
        onCalculator: () => showCalculatorSheet(context),
        onTextSize: _cycleTextSize,
        onRules: _showRules,
        onSubmit: _confirmSubmit,
      ),
    );
  }
}

/// The first load: skeletons, or a retry if it failed.
class ExamLoadView extends StatelessWidget {
  const ExamLoadView({super.key, required this.failed, required this.onRetry});

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Pastels.page,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: failed
              ? Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: RoundTool(
                        icon: HugeIcons.strokeRoundedCancel01,
                        label: ExamCopy.close,
                        size: 44,
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    HistoryMessage(
                      pose: CloudPose.sad,
                      text: ExamCopy.loadFailed,
                      line: ExamCopy.checkConnection,
                      button: ExamCopy.retry,
                      onTap: onRetry,
                    ),
                  ],
                )
              : const SkeletonShimmer(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Skeleton(height: 44, circle: true),
                          SizedBox(width: 12),
                          Expanded(child: Skeleton(height: 36, radius: 12)),
                          SizedBox(width: 12),
                          Skeleton(width: 96, height: 44, radius: 22),
                        ],
                      ),
                      SizedBox(height: 16),
                      Skeleton(height: 8, radius: 4),
                      SizedBox(height: 18),
                      Skeleton(height: 150, radius: 28),
                      SizedBox(height: 16),
                      Skeleton(height: 64, radius: 24),
                      SizedBox(height: 10),
                      Skeleton(height: 64, radius: 24),
                      SizedBox(height: 10),
                      Skeleton(height: 64, radius: 24),
                      SizedBox(height: 10),
                      Skeleton(height: 64, radius: 24),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

/// What the exam looks like, from plain data. Holds no app state.
class ExamView extends StatelessWidget {
  const ExamView({
    super.key,
    required this.subjectCode,
    required this.questions,
    required this.currentIndex,
    required this.secondsLeft,
    required this.textScale,
    required this.busy,
    required this.timeUp,
    required this.strikes,
    required this.onSelect,
    required this.onClear,
    required this.onPrevious,
    required this.onNext,
    required this.onMark,
    required this.onPalette,
    required this.onCalculator,
    required this.onTextSize,
    required this.onRules,
    required this.onSubmit,
  });

  final String subjectCode;
  final List<ExamQuestion> questions;
  final int currentIndex;
  final int secondsLeft;
  final double textScale;
  final bool busy;

  /// True while an exam that ran out of time is being sent.
  final bool timeUp;

  /// Strikes so far, when the banner should show; 0 hides it.
  final int strikes;
  final ValueChanged<int> onSelect;
  final VoidCallback onClear;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onMark;
  final VoidCallback onPalette;
  final VoidCallback onCalculator;
  final VoidCallback onTextSize;
  final VoidCallback onRules;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final q = questions[currentIndex];
    final answered = questions.where((x) => x.selectedOption != null).length;
    final isLast = currentIndex == questions.length - 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Pastels.page,
        body: Stack(
          children: [
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: ExamTopBar(
                      subjectCode: subjectCode,
                      number: currentIndex + 1,
                      total: questions.length,
                      secondsLeft: secondsLeft,
                      onClose: onSubmit,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: AnsweredBar(
                      answered: answered,
                      total: questions.length,
                    ),
                  ),
                  Expanded(
                    child: MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        textScaler: TextScaler.linear(textScale),
                      ),
                      child: ListView(
                        key: PageStorageKey('q$currentIndex'),
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                        children: [
                          QuestionCard(number: currentIndex + 1, stem: q.stem),
                          const SizedBox(height: 16),
                          for (var i = 0; i < q.options.length; i++) ...[
                            OptionCard(
                              index: i,
                              text: q.options[i],
                              selected: q.selectedOption == i,
                              onTap: () => onSelect(i),
                            ),
                            const SizedBox(height: 10),
                          ],
                          if (q.selectedOption != null)
                            Center(
                              child: TextButton(
                                onPressed: onClear,
                                style: TextButton.styleFrom(
                                  shape: const StadiumBorder(),
                                ),
                                child: Text(
                                  ExamCopy.clearAnswer,
                                  style: AppTypography.brand(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Pastels.muted,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(28)),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x0F061633),
                          blurRadius: 20,
                          offset: Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        ToolsRow(
                          marked: q.markedForReview,
                          onMark: onMark,
                          onPalette: onPalette,
                          onCalculator: onCalculator,
                          onTextSize: onTextSize,
                          onRules: onRules,
                        ),
                        const SizedBox(height: 12),
                        ExamBottomBar(
                          canGoBack: currentIndex > 0,
                          isLast: isLast,
                          busy: busy,
                          onPrevious: onPrevious,
                          onNext: onNext,
                          onSubmit: onSubmit,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (strikes > 0)
              Positioned(
                left: 16,
                right: 16,
                top: MediaQuery.paddingOf(context).top + 8,
                child: StrikeBanner(strikes: strikes),
              ),
            if (timeUp) const Positioned.fill(child: TimeUpCover()),
          ],
        ),
      ),
    );
  }
}
