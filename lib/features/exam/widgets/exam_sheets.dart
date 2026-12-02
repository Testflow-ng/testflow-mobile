import 'package:flutter/material.dart';

import '../../../core/models/exam.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/cloud_mascot.dart';
import '../../../shared/widgets/cloud_sheet.dart';
import '../../../shared/widgets/one_line_text.dart';
import '../../../shared/widgets/pill_button.dart';
import '../exam_copy.dart';

/// Opens [child] as a drag-down sheet over the exam.
Future<T?> showExamSheet<T>(
  BuildContext context,
  Widget child, {
  bool dismissible = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: dismissible,
    enableDrag: dismissible,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x6B061633),
    builder: (_) => SingleChildScrollView(child: child),
  );
}

class _PlainSheet extends StatelessWidget {
  const _PlainSheet({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Pastels.page,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(20, 10, 20, 24 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFD5DBE5),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          const SizedBox(height: 18),
          OneLineText(
            title,
            alignment: Alignment.center,
            style: AppTypography.brand(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Pastels.ink,
            ),
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

/// Every question as a round numbered chip: answered blue, marked yellow,
/// current outlined, the rest grey. Tapping one jumps there.
class PaletteSheet extends StatelessWidget {
  const PaletteSheet({
    super.key,
    required this.questions,
    required this.currentIndex,
    required this.onSubmit,
  });

  final List<ExamQuestion> questions;
  final int currentIndex;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final maxGrid = MediaQuery.sizeOf(context).height * 0.45;
    return _PlainSheet(
      title: ExamCopy.paletteTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxGrid),
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < questions.length; i++)
                    _Cell(
                      number: i + 1,
                      answered: questions[i].selectedOption != null,
                      marked: questions[i].markedForReview,
                      current: i == currentIndex,
                      onTap: () => Navigator.of(context).pop(i),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              _Key(color: AppColors.primary, label: ExamCopy.answered),
              _Key(color: Color(0xFFFDE68A), label: ExamCopy.marked),
              _Key(color: Color(0xFFE8EDF4), label: ExamCopy.skipped),
            ],
          ),
          const SizedBox(height: 20),
          PillButton(
            label: ExamCopy.submit,
            expand: true,
            onPressed: () {
              Navigator.of(context).pop();
              onSubmit();
            },
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.number,
    required this.answered,
    required this.marked,
    required this.current,
    required this.onTap,
  });

  final int number;
  final bool answered;
  final bool marked;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fill = marked
        ? Pastels.butter.fill
        : answered
            ? AppColors.primary
            : const Color(0xFFE8EDF4);
    final fg = marked
        ? Pastels.butter.deep
        : answered
            ? Colors.white
            : Pastels.ink;
    return Semantics(
      button: true,
      selected: current,
      label:
          '$number, ${marked ? ExamCopy.marked : answered ? ExamCopy.answered : ExamCopy.skipped}',
      excludeSemantics: true,
      child: Material(
        color: fill,
        shape: CircleBorder(
          side: current
              ? const BorderSide(color: Pastels.ink, width: 2.5)
              : BorderSide.none,
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: Text(
                '$number',
                style: AppTypography.brand(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: fg,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.brand(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Pastels.muted,
          ),
        ),
      ],
    );
  }
}

/// The exam rules, as a cloud sheet with numbered rows.
class RulesSheet extends StatelessWidget {
  const RulesSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return CloudSheet(
      title: ExamCopy.rulesTitle,
      lead: ExamCopy.rulesLead,
      pose: CloudPose.think,
      handle: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < ExamCopy.rulesList.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Pastels.at(i).fill,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: AppTypography.brand(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Pastels.at(i).deep,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      ExamCopy.rulesList[i],
                      style: AppTypography.brand(
                        fontSize: 15,
                        height: 1.4,
                        color: Pastels.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 6),
          PillButton(
            label: ExamCopy.gotIt,
            expand: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

enum SubmitChoice { submit, goToSkipped }

/// The custom submit check: answered, skipped and marked counts, time left,
/// a jump to the first skipped question, and Submit / Keep going.
class SubmitSheet extends StatelessWidget {
  const SubmitSheet({
    super.key,
    required this.answered,
    required this.skipped,
    required this.marked,
    required this.secondsLeft,
  });

  final int answered;
  final int skipped;
  final int marked;
  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final done = skipped == 0;
    return CloudSheet(
      title: ExamCopy.submitTitle,
      lead: done ? ExamCopy.allAnswered : ExamCopy.reviewLead,
      pose: done ? CloudPose.celebrate : CloudPose.think,
      handle: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _Count(
                  pastel: Pastels.mint,
                  value: answered,
                  label: ExamCopy.answered,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Count(
                  pastel: Pastels.butter,
                  value: skipped,
                  label: ExamCopy.skipped,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Count(
                  pastel: Pastels.lavender,
                  value: marked,
                  label: ExamCopy.marked,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OneLineText(
            ExamCopy.minutesLeft(secondsLeft),
            alignment: Alignment.center,
            style: AppTypography.brand(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Pastels.muted,
            ),
          ),
          if (!done) ...[
            const SizedBox(height: 4),
            OneLineText(
              ExamCopy.skippedScoreZero,
              alignment: Alignment.center,
              style: AppTypography.brand(
                fontSize: 13,
                color: Pastels.butter.deep,
              ),
            ),
          ],
          const SizedBox(height: 18),
          PillButton(
            label: ExamCopy.submit,
            expand: true,
            onPressed: () => Navigator.of(context).pop(SubmitChoice.submit),
          ),
          const SizedBox(height: 8),
          if (!done)
            _Quiet(
              label: ExamCopy.goToSkipped,
              color: AppColors.primary,
              onTap: () => Navigator.of(context).pop(SubmitChoice.goToSkipped),
            ),
          _Quiet(
            label: ExamCopy.keepGoing,
            color: Pastels.ink,
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(
      {required this.pastel, required this.value, required this.label});

  final Pastel pastel;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84,
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: BoxDecoration(
        color: pastel.fill,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OneLineText(
            '$value',
            style: AppTypography.brand(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Pastels.ink,
            ),
          ),
          const Spacer(),
          OneLineText(
            label,
            style: AppTypography.brand(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: pastel.deep,
            ),
          ),
        ],
      ),
    );
  }
}

class _Quiet extends StatelessWidget {
  const _Quiet({required this.label, required this.color, required this.onTap});

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(shape: const StadiumBorder()),
        child: Text(
          label,
          style: AppTypography.brand(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// Full-screen cover while an exam that ran out of time is being sent.
class TimeUpCover extends StatelessWidget {
  const TimeUpCover({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xE6F6F8FB),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CloudMascot(
              pose: CloudPose.think,
              float: AlwaysStoppedAnimation(0),
              width: 130,
              grounded: true,
            ),
            const SizedBox(height: 18),
            Text(
              ExamCopy.timeUp,
              style: AppTypography.brand(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Pastels.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              ExamCopy.submitting,
              style: AppTypography.brand(fontSize: 15, color: Pastels.muted),
            ),
            const SizedBox(height: 20),
            const SizedBox.square(
              dimension: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.8,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
