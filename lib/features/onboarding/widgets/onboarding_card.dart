import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/pill_button.dart';
import '../onboarding_pages.dart';

/// The white card: title, text, "Get started" and the next arrow with its
/// progress ring.
class OnboardingCard extends StatelessWidget {
  const OnboardingCard({
    super.key,
    required this.pageIndex,
    required this.shelf,
    required this.onNext,
    required this.onFinish,
  });

  final int pageIndex;
  final Color shelf;
  final VoidCallback onNext;
  final VoidCallback onFinish;

  static const _radius = 36.0;
  static const _ink = Color(0xFF14161C);
  static const _muted = Color(0xFF5B6478);

  @override
  Widget build(BuildContext context) {
    final isLast = pageIndex == onboardingPages.length - 1;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: _radius,
          child: ColoredBox(color: shelf),
        ),
        DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(_radius)),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 32, 24, 20 + bottomInset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SteadyText(
                  pageIndex: pageIndex,
                  texts: [for (final p in onboardingPages) p.title],
                  style: AppTypography.brand(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.9,
                    height: 1.1,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 12),
                _SteadyText(
                  pageIndex: pageIndex,
                  texts: [for (final p in onboardingPages) p.body],
                  style: AppTypography.brand(
                    fontSize: 16,
                    height: 1.45,
                    color: _muted,
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    PillButton(label: 'Get started', onPressed: onFinish),
                    const Spacer(),
                    _NextButton(
                      progress: (pageIndex + 1) / onboardingPages.length,
                      label: isLast ? 'Get started' : 'Next',
                      onPressed: isLast ? onFinish : onNext,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Cross-fades between pages while holding the height of the longest text,
/// so the card never jumps when the page changes.
class _SteadyText extends StatelessWidget {
  const _SteadyText({
    required this.pageIndex,
    required this.texts,
    required this.style,
  });

  final int pageIndex;
  final List<String> texts;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        for (final text in texts)
          ExcludeSemantics(
            child: Opacity(
              opacity: 0,
              child: Text(text, textAlign: TextAlign.center, style: style),
            ),
          ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.08),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: Text(
            texts[pageIndex],
            key: ValueKey(pageIndex),
            textAlign: TextAlign.center,
            style: style,
          ),
        ),
      ],
    );
  }
}

/// A round blue button with a ring around it that fills as you go.
class _NextButton extends StatelessWidget {
  const _NextButton({
    required this.progress,
    required this.label,
    required this.onPressed,
  });

  final double progress;
  final String label;
  final VoidCallback onPressed;

  static const _size = 66.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: progress),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => CustomPaint(
          painter: _RingPainter(value),
          child: child,
        ),
        child: SizedBox.square(
          dimension: _size,
          child: Center(
            child: Container(
              width: _size - 14,
              height: _size - 14,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Material(
                type: MaterialType.transparency,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onPressed,
                  child: const Center(
                    child: AppIcon(
                      HugeIcons.strokeRoundedArrowRight01,
                      size: 24,
                      strokeWidth: 2.2,
                      color: AppColors.primaryForeground,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 3.0;
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    canvas.drawCircle(
      rect.center,
      arc.width / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = const Color(0xFFE6E8EE),
    );
    canvas.drawArc(
      arc,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
