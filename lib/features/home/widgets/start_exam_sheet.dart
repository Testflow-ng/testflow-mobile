import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/models/subject.dart';
import '../../../core/offline/offline_exam.dart';
import '../../../core/offline/offline_providers.dart';
import '../../../core/providers/api_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/choice_pill.dart';
import '../../../shared/widgets/cloud_mascot.dart';
import '../../../shared/widgets/cloud_sheet.dart';
import '../../../shared/widgets/dropdown_pill.dart';
import '../../../shared/widgets/one_line_text.dart';
import '../../auth/widgets/auth_inputs.dart';
import '../../practice/practice_copy.dart';

Future<void> showStartExamSheet(BuildContext context, Subject subject) {
  return showModalBottomSheet<void>(
    context: context,
    // The root navigator, or the shell's floating nav bar draws on top of the
    // sheet and swallows the Start button.
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x6B061633),
    builder: (_) => SingleChildScrollView(
      child: StartExamSheet(subject: subject),
    ),
  );
}

/// Pick a topic, how many questions and how long, then start. Optional, so it
/// can be dragged away (RULE.md MOBILE-8).
class StartExamSheet extends ConsumerStatefulWidget {
  const StartExamSheet({super.key, required this.subject});

  final Subject subject;

  @override
  ConsumerState<StartExamSheet> createState() => _StartExamSheetState();
}

class _StartExamSheetState extends ConsumerState<StartExamSheet> {
  static const _countOptions = [10, 20, 30, 40, 50];

  SubjectTopic? _topic;
  late int _count = _defaultCount(widget.subject.questionCount);
  double _pace = 1;

  /// Set when the student picks Custom; null means use [_pace].
  int? _customMinutes;
  bool _starting = false;
  String? _problem;

  int get _available => _topic?.totalQuestions ?? widget.subject.questionCount;

  static int _defaultCount(int available) {
    if (available >= 20) return 20;
    for (final option in _countOptions.reversed) {
      if (option <= available) return option;
    }
    return available;
  }

  List<int> get _counts {
    final fits = _countOptions.where((o) => o <= _available).toList();
    return fits.isEmpty ? [_available] : fits;
  }

  // At least a minute, whatever the pace.
  int get _paceMinutes => (_count * _pace).round().clamp(1, 180);

  int get _minutes => _customMinutes ?? _paceMinutes;

  void _stepMinutes(int by) => setState(
        () => _customMinutes = ((_customMinutes ?? _paceMinutes) + by)
            .clamp(_minMinutes, _maxMinutes),
      );

  static const _minMinutes = 1;
  static const _maxMinutes = 180;
  static const _step = 5;

  void _pickTopic(SubjectTopic? topic) => setState(() {
        _topic = topic;
        if (_count > _available) _count = _defaultCount(_available);
      });

  /// Ask the server for a paper; fall back to the downloaded bank only when
  /// the network can't be reached. Any other answer (a 409 saying there are no
  /// questions, say) is shown, not routed around.
  Future<void> _start() async {
    if (_starting) return;
    setState(() {
      _starting = true;
      _problem = null;
    });
    try {
      final session = await ref.read(examRepositoryProvider).start(
            subject: widget.subject.code,
            questionCount: _count,
            durationMinutes: _minutes,
            topicId: _topic?.id,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      context.push(AppRoutes.exam(session.id));
    } on ApiException catch (e) {
      if (e.isNetwork && await _startOffline()) return;
      if (mounted) {
        setState(
          () => _problem = e.isNetwork ? PracticeCopy.startFailed : e.message,
        );
      }
    } catch (_) {
      if (await _startOffline()) return;
      if (mounted) setState(() => _problem = PracticeCopy.startFailed);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  /// False when nothing is downloaded, so the caller reports the failure.
  Future<bool> _startOffline() async {
    final offline = ref.read(offlineExamProvider);
    if (!offline.canSit(widget.subject.id)) return false;
    try {
      final session = await offline.start(
        subject: widget.subject,
        questionCount: _count,
        durationMinutes: _minutes,
        topicId: _topic?.id,
      );
      if (!mounted) return true;
      Navigator.of(context).pop();
      context.push(AppRoutes.exam(session.id));
      return true;
    } on OfflineExamException catch (e) {
      if (mounted) setState(() => _problem = e.message);
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final subject = widget.subject;
    final downloaded = ref.watch(isDownloadedProvider(subject.id));
    final topics = [
      for (final t
          in ref.watch(subjectTopicsProvider(subject.id)).valueOrNull ??
              const <SubjectTopic>[])
        if (t.id != null && t.totalQuestions > 0) t,
    ];

    return CloudSheet(
      title: subject.code,
      lead: subject.displayTitle ?? PracticeCopy.noTitle,
      pose: CloudPose.think,
      handle: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_problem != null) FormProblem(message: _problem!),
          if (topics.isNotEmpty) ...[
            const ChoiceLabel(PracticeCopy.topic),
            DropdownPill(
              semanticLabel: PracticeCopy.chooseTopic,
              selected: _topic?.id ?? '',
              onSelected: (id) => _pickTopic(
                id.isEmpty ? null : topics.firstWhere((t) => t.id == id),
              ),
              options: [
                const DropdownOption('', PracticeCopy.allTopics),
                for (final t in topics) DropdownOption(t.id!, t.name),
              ],
            ),
            const SizedBox(height: 18),
          ],
          const ChoiceLabel(PracticeCopy.questions),
          _Choices(
            children: [
              for (final n in _counts)
                ChoicePill(
                  label: '$n',
                  selected: _count == n,
                  onTap: () => setState(() => _count = n),
                ),
            ],
          ),
          const SizedBox(height: 18),
          const ChoiceLabel(PracticeCopy.time),
          _Choices(
            children: [
              for (final entry in PracticeCopy.paces.entries)
                ChoicePill(
                  label: entry.key,
                  selected: _customMinutes == null && _pace == entry.value,
                  onTap: () => setState(() {
                    _pace = entry.value;
                    _customMinutes = null;
                  }),
                ),
              ChoicePill(
                label: PracticeCopy.custom,
                selected: _customMinutes != null,
                onTap: () => setState(() => _customMinutes ??= _paceMinutes),
              ),
            ],
          ),
          if (_customMinutes != null) ...[
            const SizedBox(height: 12),
            _MinutesStepper(
              minutes: _customMinutes!,
              onLess: _customMinutes! > _minMinutes
                  ? () => _stepMinutes(-_step)
                  : null,
              onMore: _customMinutes! < _maxMinutes
                  ? () => _stepMinutes(_step)
                  : null,
            ),
          ],
          const SizedBox(height: 20),
          _Note(
            icon: HugeIcons.strokeRoundedClock01,
            text: PracticeCopy.summary(_count, _minutes),
          ),
          if (downloaded) ...[
            const SizedBox(height: 8),
            const _Note(
              icon: HugeIcons.strokeRoundedDownload04,
              text: PracticeCopy.offline,
            ),
          ],
          const SizedBox(height: 18),
          SubmitPill(
            label: PracticeCopy.start,
            onPressed: _start,
            busy: _starting,
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                context.push(AppRoutes.leaderboard, extra: subject);
              },
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: AppColors.primary,
                textStyle: AppTypography.brand(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const AppIcon(
                HugeIcons.strokeRoundedAward01,
                size: 18,
                color: AppColors.primary,
              ),
              label: const Text(PracticeCopy.top10),
            ),
          ),
        ],
      ),
    );
  }
}

/// Option pills, wrapping onto a second line rather than hiding any off the
/// edge (RULE.md MOBILE-10).
class _Choices extends StatelessWidget {
  const _Choices({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 8, runSpacing: 8, children: children);
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});

  final List<List<dynamic>> icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIcon(icon, size: 18, color: Pastels.muted),
        const SizedBox(width: 8),
        Expanded(
          child: OneLineText(
            text,
            style: AppTypography.brand(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Pastels.muted,
            ),
          ),
        ),
      ],
    );
  }
}

/// Custom time: minus, the minutes, plus.
class _MinutesStepper extends StatelessWidget {
  const _MinutesStepper({
    required this.minutes,
    required this.onLess,
    required this.onMore,
  });

  final int minutes;
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Pastels.page,
        borderRadius: BorderRadius.circular(56),
        border: Border.all(color: const Color(0xFFDCE3EE)),
      ),
      child: Row(
        children: [
          _StepButton(
            label: PracticeCopy.fewerMinutes,
            icon: HugeIcons.strokeRoundedMinusSign,
            onTap: onLess,
          ),
          Expanded(
            child: OneLineText(
              PracticeCopy.minutes(minutes),
              alignment: Alignment.center,
              style: AppTypography.brand(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Pastels.ink,
              ),
            ),
          ),
          _StepButton(
            label: PracticeCopy.moreMinutes,
            icon: HugeIcons.strokeRoundedPlusSign,
            onTap: onMore,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final List<List<dynamic>> icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Material(
        color: enabled ? AppColors.primary : const Color(0xFFE6E9F0),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: AppIcon(
                icon,
                size: 20,
                strokeWidth: 2.2,
                color: enabled ? Colors.white : Pastels.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
