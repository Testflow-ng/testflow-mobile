import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../shared/widgets/cloud_mascot.dart';
import '../onboarding_pages.dart';

/// The top half: twinkling sparkles, a shelf, and each page's mascot and
/// object standing on it. The figures swipe; the sparkles and shelf stay put.
class OnboardingArt extends StatelessWidget {
  const OnboardingArt({
    super.key,
    required this.controller,
    required this.shelf,
    required this.float,
    required this.twinkle,
    required this.onPageChanged,
  });

  final PageController controller;
  final Color shelf;
  final Animation<double> float;
  final Animation<double> twinkle;
  final ValueChanged<int> onPageChanged;

  static const shelfHeight = 56.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(painter: _SparklesPainter(twinkle)),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: shelfHeight,
          child: ColoredBox(color: shelf),
        ),
        SafeArea(
          bottom: false,
          child: PageView.builder(
            controller: controller,
            itemCount: onboardingPages.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) => _Figures(
              page: onboardingPages[index],
              index: index,
              controller: controller,
              float: float,
            ),
          ),
        ),
      ],
    );
  }
}

class _Figures extends StatelessWidget {
  const _Figures({
    required this.page,
    required this.index,
    required this.controller,
    required this.float,
  });

  final OnboardingPageData page;
  final int index;
  final PageController controller;
  final Animation<double> float;

  /// Where feet and bases meet the shelf, measured up from the bottom.
  static const _footLine = OnboardingArt.shelfHeight * 0.45;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final mascotWidth = math.min(box.maxWidth * 0.56, box.maxHeight * 0.55);
        final objectWidth = mascotWidth * 0.62;

        return AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final page = controller.hasClients &&
                    controller.position.hasContentDimensions
                ? controller.page ?? index.toDouble()
                : index.toDouble();
            final distance = (page - index).clamp(-1.0, 1.0);
            final scale = 1 - 0.18 * distance.abs();
            final parallax = distance * box.maxWidth * 0.35;

            return Stack(
              children: [
                Positioned(
                  bottom: _footLine,
                  left: box.maxWidth * 0.55 - parallax,
                  width: objectWidth,
                  child: Transform.scale(
                    scale: scale,
                    alignment: Alignment.bottomCenter,
                    child: GroundShadow(
                      width: objectWidth * 0.85,
                      child: Image.asset(
                        this.page.object,
                        width: objectWidth,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: _footLine,
                  left: box.maxWidth * 0.08,
                  width: mascotWidth,
                  child: Transform.scale(
                    scale: scale,
                    alignment: Alignment.bottomCenter,
                    child: CloudMascot(
                      pose: this.page.pose,
                      float: float,
                      width: mascotWidth,
                      grounded: true,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _SparklesPainter extends CustomPainter {
  _SparklesPainter(this.twinkle) : super(repaint: twinkle);

  final Animation<double> twinkle;

  // (x, y, size, phase) as fractions of the area.
  static const _stars = [
    (0.50, 0.10, 0.050, 0.0),
    (0.62, 0.20, 0.085, 0.3),
    (0.36, 0.25, 0.040, 0.6),
    (0.86, 0.30, 0.060, 0.15),
    (0.12, 0.38, 0.030, 0.8),
    (0.78, 0.48, 0.035, 0.45),
    (0.22, 0.14, 0.028, 0.7),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, y, s, phase) in _stars) {
      final glow =
          0.55 + 0.45 * math.sin((twinkle.value + phase) * 2 * math.pi);
      final r = size.width * s * (0.85 + 0.15 * glow);
      _star(
        canvas,
        Offset(size.width * x, size.height * y),
        r,
        Paint()..color = Colors.white.withValues(alpha: 0.5 + 0.5 * glow),
      );
    }
  }

  /// A four-pointed sparkle with curved, pinched sides.
  void _star(Canvas canvas, Offset c, double r, Paint paint) {
    final pinch = r * 0.12;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + pinch, c.dy - pinch, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + pinch, c.dy + pinch, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - pinch, c.dy + pinch, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - pinch, c.dy - pinch, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_SparklesPainter old) => false;
}
