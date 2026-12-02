import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/math_text.dart';
import '../../../shared/widgets/one_line_text.dart';
import '../exam_copy.dart';

const _line = Color(0xFFE6E9F0);
const _coral = Pastel(Color(0xFFFFE4DE), Color(0xFFC4320A));

/// A round white button with one icon, the exam screen's small control.
class RoundTool extends StatelessWidget {
  const RoundTool({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.size = 48,
  });

  final List<List<dynamic>> icon;
  final String label;
  final VoidCallback? onTap;

  /// Filled butter, for a switched-on tool such as Mark for review.
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: active ? Pastels.butter.fill : Colors.white,
          shape: CircleBorder(
            side: BorderSide(color: active ? Pastels.butter.deep : _line),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(
              dimension: size,
              child: Center(
                child: AppIcon(
                  icon,
                  size: 21,
                  color: active ? Pastels.butter.deep : Pastels.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Time left as a white pill; coral in the last minute.
class TimerPill extends StatelessWidget {
  const TimerPill({super.key, required this.secondsLeft});

  final int secondsLeft;

  static String format(int s) {
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(sec)}' : '${two(m)}:${two(sec)}';
  }

  @override
  Widget build(BuildContext context) {
    final low = secondsLeft <= 60;
    final fg = low ? _coral.deep : Pastels.ink;
    return Semantics(
      label: '${ExamCopy.timeLeft} ${format(secondsLeft)}',
      excludeSemantics: true,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: low ? _coral.fill : Colors.white,
          borderRadius: BorderRadius.circular(44),
          border: Border.all(color: low ? _coral.deep : _line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(HugeIcons.strokeRoundedClock01, size: 18, color: fg),
            const SizedBox(width: 6),
            Text(
              format(secondsLeft),
              style: AppTypography.brand(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: fg,
              ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Close button, subject and question number, and the timer.
class ExamTopBar extends StatelessWidget {
  const ExamTopBar({
    super.key,
    required this.subjectCode,
    required this.number,
    required this.total,
    required this.secondsLeft,
    required this.onClose,
  });

  final String subjectCode;
  final int number;
  final int total;
  final int secondsLeft;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RoundTool(
          icon: HugeIcons.strokeRoundedCancel01,
          label: ExamCopy.close,
          onTap: onClose,
          size: 44,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OneLineText(
                subjectCode,
                style: AppTypography.brand(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: Pastels.ink,
                ),
              ),
              OneLineText(
                ExamCopy.questionOf(number, total),
                style: AppTypography.brand(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Pastels.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        TimerPill(secondsLeft: secondsLeft),
      ],
    );
  }
}

/// How much of the paper is answered, as a thin rounded bar.
class AnsweredBar extends StatelessWidget {
  const AnsweredBar({super.key, required this.answered, required this.total});

  final int answered;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$answered of $total ${ExamCopy.answered.toLowerCase()}',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: total == 0 ? 0 : answered / total,
          minHeight: 8,
          backgroundColor: const Color(0xFFE8EDF4),
          color: AppColors.primary,
        ),
      ),
    );
  }
}

/// The question in a big white card, with a lavender "Question 3" chip.
class QuestionCard extends StatelessWidget {
  const QuestionCard({super.key, required this.number, required this.stem});

  final int number;
  final String stem;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Pastels.lavender.fill,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              ExamCopy.questionChip(number),
              style: AppTypography.brand(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Pastels.lavender.deep,
              ),
            ),
          ),
          const SizedBox(height: 14),
          MathText(
            stem,
            style: AppTypography.brand(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              height: 1.4,
              color: Pastels.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// One option: a letter in a circle and the answer. Solid blue when picked.
class OptionCard extends StatelessWidget {
  const OptionCard({
    super.key,
    required this.index,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final letter = String.fromCharCode(65 + index);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: selected ? AppColors.primary : _line,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : Pastels.page,
                    shape: BoxShape.circle,
                    border: selected ? null : Border.all(color: _line),
                  ),
                  child: Center(
                    child: Text(
                      letter,
                      style: AppTypography.brand(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: selected ? AppColors.primary : Pastels.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: MathText(
                    text,
                    style: AppTypography.brand(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                      color: selected ? Colors.white : Pastels.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The four round tools above the bottom bar.
class ToolsRow extends StatelessWidget {
  const ToolsRow({
    super.key,
    required this.marked,
    required this.onMark,
    required this.onPalette,
    required this.onCalculator,
    required this.onTextSize,
    required this.onRules,
  });

  final bool marked;
  final VoidCallback onMark;
  final VoidCallback onPalette;
  final VoidCallback onCalculator;
  final VoidCallback onTextSize;
  final VoidCallback onRules;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        RoundTool(
          icon: HugeIcons.strokeRoundedFlag02,
          label: ExamCopy.mark,
          active: marked,
          onTap: onMark,
        ),
        RoundTool(
          icon: HugeIcons.strokeRoundedGridView,
          label: ExamCopy.allQuestions,
          onTap: onPalette,
        ),
        RoundTool(
          icon: HugeIcons.strokeRoundedCalculator,
          label: ExamCopy.calculator,
          onTap: onCalculator,
        ),
        RoundTool(
          icon: HugeIcons.strokeRoundedTextFont,
          label: ExamCopy.textSize,
          onTap: onTextSize,
        ),
        RoundTool(
          icon: HugeIcons.strokeRoundedInformationCircle,
          label: ExamCopy.rules,
          onTap: onRules,
        ),
      ],
    );
  }
}

/// Previous as a round button, Next (or Submit on the last question) as a
/// big blue pill.
class ExamBottomBar extends StatelessWidget {
  const ExamBottomBar({
    super.key,
    required this.canGoBack,
    required this.isLast,
    required this.busy,
    required this.onPrevious,
    required this.onNext,
    required this.onSubmit,
  });

  final bool canGoBack;
  final bool isLast;
  final bool busy;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RoundTool(
          icon: HugeIcons.strokeRoundedArrowLeft01,
          label: ExamCopy.previous,
          onTap: canGoBack ? onPrevious : null,
          size: 58,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 58,
            child: FilledButton(
              onPressed: busy ? null : (isLast ? onSubmit : onNext),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor:
                    AppColors.primary.withValues(alpha: 0.6),
                shape: const StadiumBorder(),
              ),
              child: busy
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isLast ? ExamCopy.submit : ExamCopy.next,
                          style: AppTypography.brand(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        AppIcon(
                          isLast
                              ? HugeIcons.strokeRoundedTick02
                              : HugeIcons.strokeRoundedArrowRight01,
                          size: 20,
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A coral banner that drops in at the top when a strike is recorded.
class StrikeBanner extends StatelessWidget {
  const StrikeBanner({super.key, required this.strikes});

  final int strikes;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: _coral.fill,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _coral.deep.withValues(alpha: 0.4)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A061633),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            AppIcon(
              HugeIcons.strokeRoundedAlert02,
              size: 22,
              color: _coral.deep,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  OneLineText(
                    ExamCopy.strike(strikes),
                    style: AppTypography.brand(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: _coral.deep,
                    ),
                  ),
                  OneLineText(
                    ExamCopy.strikeLine,
                    style: AppTypography.brand(
                      fontSize: 12,
                      color: _coral.deep,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
