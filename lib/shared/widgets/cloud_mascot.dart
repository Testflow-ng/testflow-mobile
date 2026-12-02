import 'dart:math' as math;

import 'package:flutter/material.dart';

enum CloudPose {
  wave('assets/images/mascot/mascot_wave.webp'),
  think('assets/images/mascot/mascot_think.webp'),
  sad('assets/images/mascot/mascot_sad.webp'),
  celebrate('assets/images/mascot/mascot_celebrate.webp');

  const CloudPose(this.asset);
  final String asset;
}

/// The cloud mascot over a soft shadow.
///
/// Floating, it bobs above the shadow (the splash sky). [grounded], its feet
/// stay on the shadow and it only breathes, for when it stands on something.
/// [float] is a looping 0 → 1 animation. Pass a stopped one for a still pose.
class CloudMascot extends StatelessWidget {
  const CloudMascot({
    super.key,
    required this.pose,
    required this.float,
    this.width = 240,
    this.grounded = false,
    this.semanticLabel,
  });

  final CloudPose pose;
  final Animation<double> float;
  final double width;
  final bool grounded;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final lift = width * 0.035;
    final image = Image.asset(
      pose.asset,
      width: width,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );

    if (grounded) {
      return GroundShadow(
        width: width * 0.6,
        child: AnimatedBuilder(
          animation: float,
          builder: (context, child) {
            final breath = math.sin(float.value * 2 * math.pi);
            return Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.diagonal3Values(
                1 - breath * 0.008,
                1 + breath * 0.014,
                1,
              ),
              child: child,
            );
          },
          child: image,
        ),
      );
    }

    return AnimatedBuilder(
      animation: float,
      builder: (context, child) {
        final wave = math.sin(float.value * 2 * math.pi);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(offset: Offset(0, wave * lift), child: child),
            SizedBox(height: width * 0.05),
            Transform.scale(
              scale: 0.9 + wave * 0.08,
              child: _Shadow(width: width * 0.5),
            ),
          ],
        );
      },
      child: image,
    );
  }
}

/// A contact shadow tucked under [child]'s bottom edge, so it reads as
/// standing on the surface below.
class GroundShadow extends StatelessWidget {
  const GroundShadow({super.key, required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final height = width * 0.16;
    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        Positioned(bottom: -height * 0.5, child: _Shadow(width: width)),
        child,
      ],
    );
  }
}

class _Shadow extends StatelessWidget {
  const _Shadow({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, width * 0.16),
      painter: const _ShadowPainter(),
    );
  }
}

/// A soft oval: a radial fade drawn as a circle, then squashed flat.
class _ShadowPainter extends CustomPainter {
  const _ShadowPainter();

  static const _color = Color(0xFF1C4F8C);

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    final center = Offset(radius, radius);
    canvas
      ..save()
      ..scale(1, size.height / size.width);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _color.withValues(alpha: 0.30),
            _color.withValues(alpha: 0.12),
            _color.withValues(alpha: 0),
          ],
          stops: const [0, 0.5, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShadowPainter oldDelegate) => false;
}
