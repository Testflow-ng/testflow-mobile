import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'flo_pose.dart';
import 'flo_rig.dart';

/// Flo's materials. Three tones and nothing else — no gradient, no glow, no
/// fake 3D. The character has to survive being printed in one colour, which is
/// the test that keeps a mascot from becoming a render.
class FloPalette {
  /// Outline and every facial feature.
  final Color ink;

  /// The sheet itself.
  final Color paper;

  /// The printed matter on the sheet: the fold's underside, the margin rule,
  /// the writing lines.
  final Color print;

  /// Catchlights and the inside of the fold. Whatever Flo is sitting on.
  final Color light;

  const FloPalette({
    required this.ink,
    required this.paper,
    required this.print,
    required this.light,
  });

  /// Derived from one ink colour and the surface behind it, so a screen never
  /// has to invent a mascot palette.
  factory FloPalette.from({required Color ink, required Color surface}) =>
      FloPalette(
        ink: ink,
        paper: Color.alphaBlend(ink.withOpacity(0.10), surface),
        print: Color.alphaBlend(ink.withOpacity(0.36), surface),
        light: surface,
      );

  @override
  bool operator ==(Object other) =>
      other is FloPalette &&
      other.ink == ink &&
      other.paper == paper &&
      other.print == print &&
      other.light == light;

  @override
  int get hashCode => Object.hash(ink, paper, print, light);
}

/// Draws Flo on a 100 x 116 grid.
///
/// The grid is the contract: every number below is in grid units and the canvas
/// is scaled once, so Flo at 40px and Flo at 200px are the same drawing at
/// different sizes rather than two drawings with different stroke ratios.
///
/// Layout, top to bottom: sheet 8..90, face 30..66, shoulders at 58, legs to
/// 100, shoes to 110, contact shadow at 111. Props live beside the head.
class FloPainter extends CustomPainter {
  final FloPose pose;
  final FloFrame frame;
  final FloPalette palette;

  /// The ruled writing lines and their ticked boxes. Off below ~56px, where
  /// they stop being detail and become dirt.
  final bool showDetail;

  const FloPainter({
    required this.pose,
    required this.frame,
    required this.palette,
    this.showDetail = true,
  });

  static const gridWidth = 100.0;
  static const gridHeight = 116.0;

  // Anchors, named because they are referenced from several places and moving
  // the face should not mean hunting for every 45 in the file.
  static const _eyeL = Offset(39.5, 45);
  static const _eyeR = Offset(60.5, 45);
  static const _browBase = 33.4;
  static const _mouthY = 59.0;

  /// Everything rotates and scales about the point Flo stands on, not the
  /// centre of the box. Pivoting mid-body swings the feet, which is the
  /// clearest possible sign that a character is a sprite being transformed.
  static const _pivot = Offset(50, 101);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / gridWidth);

    _paintContactShadow(canvas);

    canvas.save();
    canvas.translate(0, frame.bodyY);
    canvas.translate(_pivot.dx, _pivot.dy);
    canvas.rotate(pose.tilt + frame.tilt);
    // Volume-preserving: taller is narrower.
    canvas.scale(1 / frame.stretch, frame.stretch);
    canvas.translate(-_pivot.dx, -_pivot.dy);

    _paintLegs(canvas);
    if (!pose.armsInFront) _paintArms(canvas);
    _paintBody(canvas);
    _paintPrintedMatter(canvas);

    canvas.save();
    canvas.translate(frame.faceDx, frame.faceDy);
    _paintFace(canvas);
    canvas.restore();

    if (pose.armsInFront) _paintArms(canvas);
    _paintProp(canvas);

    canvas.restore();
    canvas.restore();
  }

  // ─── Paints ───────────────────────────────────────────────────────────────

  Paint _stroke(double width, Color color) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = color;

  Paint _fill(Color color) => Paint()
    ..style = PaintingStyle.fill
    ..color = color;

  // ─── Ground ───────────────────────────────────────────────────────────────

  void _paintContactShadow(Canvas canvas) {
    // Reads as contact with the floor, and shrinks as Flo leaves it. Without
    // it a hop is a picture sliding up the screen.
    final lift = (-frame.bodyY).clamp(0.0, 14.0);
    final t = lift / 14;
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(50, 111.5),
        width: 50 - t * 14,
        height: 7 - t * 2,
      ),
      _fill(palette.ink.withOpacity(0.13 * (1 - t * 0.65))),
    );
  }

  void _paintLegs(Canvas canvas) {
    // Legs first, so the sheet covers where they join it.
    // Slightly thicker than the arms: legs carry the body, and at 5.0 they
    // read as thinner than the shoes they end in.
    final leg = _stroke(5.6, palette.ink);
    canvas.drawLine(const Offset(39, 85), const Offset(39, 100), leg);
    canvas.drawLine(const Offset(61, 85), const Offset(61, 100), leg);

    // Shoes set outboard of the legs, so the stance turns out slightly rather
    // than standing to attention.
    final shoe = _fill(palette.ink);
    for (final cx in const [36.0, 64.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, 105), width: 21, height: 8.6),
          const Radius.circular(4.3),
        ),
        shoe,
      );
    }
  }

  // ─── The sheet ────────────────────────────────────────────────────────────

  Path get _bodyPath => Path()
    ..moveTo(34, 8)
    ..lineTo(75, 8)
    ..cubicTo(79.97, 8, 84, 12.03, 84, 17)
    ..lineTo(84, 81)
    ..cubicTo(84, 85.97, 79.97, 90, 75, 90)
    ..lineTo(25, 90)
    ..cubicTo(20.03, 90, 16, 85.97, 16, 81)
    ..lineTo(16, 26)
    // The closing segment IS the fold diagonal: the dog-ear is part of the
    // silhouette rather than a shape laid on top of a rectangle.
    ..close();

  void _paintBody(Canvas canvas) {
    canvas.drawPath(_bodyPath, _fill(palette.paper));
    canvas.drawPath(_bodyPath, _stroke(4.2, palette.ink));

    // The turned corner as its own filled shape. Two layers of paper meeting
    // is what makes this a sheet rather than a rounded rectangle.
    final flapEdge = Path()
      ..moveTo(34, 8)
      ..lineTo(34, 17)
      ..cubicTo(34, 21.97, 29.97, 26, 25, 26)
      ..lineTo(16, 26);
    final flap = Path.from(flapEdge)..close();

    canvas.drawPath(flap, _fill(palette.light));
    canvas.drawPath(flap, _fill(palette.ink.withOpacity(0.07)));
    canvas.drawPath(flapEdge, _stroke(4.2, palette.ink));
  }

  void _paintPrintedMatter(Canvas canvas) {
    // The identity, and the only interior detail. A margin rule down the left
    // and two writing lines at the foot: enough to say "exam script", few
    // enough not to compete with the face.
    final rule = _stroke(2, palette.print);
    canvas.drawLine(const Offset(26, 32), const Offset(26, 84), rule);

    if (!showDetail) return;

    for (final y in const [74.0, 82.0]) {
      canvas.drawLine(Offset(41, y), Offset(76, y), rule);
      // A ticked box on each line: two questions answered, which is the one
      // joke the character tells.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(34.5, y), width: 6.4, height: 6.4),
          const Radius.circular(1.8),
        ),
        _stroke(1.6, palette.print),
      );
      canvas.drawPath(
        Path()
          ..moveTo(32.5, y)
          ..lineTo(33.9, y + 1.6)
          ..lineTo(36.7, y - 1.8),
        _stroke(1.8, palette.print),
      );
    }
  }

  // ─── Face ─────────────────────────────────────────────────────────────────

  void _paintFace(Canvas canvas) {
    if (pose.blush) {
      final blush = _fill(palette.ink.withOpacity(0.15));
      for (final cx in const [30.0, 70.0]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, 54), width: 11, height: 6.4),
          blush,
        );
      }
    }
    _paintBrows(canvas);
    _paintEyes(canvas);
    _paintMouth(canvas);
  }

  void _paintBrows(Canvas canvas) {
    final paint = _stroke(2.9, palette.ink);
    // Inner end toward the nose, outer end toward the ear. Drawn as a pair
    // rather than one mirrored shape, which is what allows a quizzical face.
    void brow(double cx, FloBrow b, {required bool mirror}) {
      final s = mirror ? -1.0 : 1.0;
      canvas.drawLine(
        Offset(cx - 5.5 * s, _browBase + b.inner + frame.browLift),
        Offset(cx + 5.5 * s, _browBase + b.outer + frame.browLift),
        paint,
      );
    }

    brow(_eyeR.dx, pose.brows.right, mirror: false);
    brow(_eyeL.dx, pose.brows.left, mirror: true);
  }

  void _paintEyes(Canvas canvas) {
    if (pose.eyes == FloEyes.closed || frame.blink > 0.82) {
      final paint = _stroke(3.2, palette.ink);
      for (final e in const [_eyeL, _eyeR]) {
        canvas.drawPath(
          Path()
            ..moveTo(e.dx - 5.4, e.dy - 0.5)
            ..quadraticBezierTo(e.dx, e.dy + 4.2, e.dx + 5.4, e.dy - 0.5),
          paint,
        );
      }
      return;
    }

    if (pose.eyes == FloEyes.squint) {
      final paint = _stroke(3.4, palette.ink);
      for (final e in const [_eyeL, _eyeR]) {
        canvas.drawPath(
          Path()
            ..moveTo(e.dx - 5.4, e.dy + 2.6)
            ..quadraticBezierTo(e.dx, e.dy - 4.0, e.dx + 5.4, e.dy + 2.6),
          paint,
        );
      }
      return;
    }

    final (rx, ry) = switch (pose.eyes) {
      FloEyes.wide => (5.8, 6.9),
      FloEyes.narrow => (5.0, 3.6),
      _ => (5.0, 5.8),
    };

    // Mid-blink the pupil squashes rather than disappearing — that is what
    // makes it read as a lid coming down and not as a dropped frame.
    final squash = 1 - frame.blink * 0.94;
    final look = Offset(
      frame.lookX.clamp(-1.5, 1.5),
      frame.lookY.clamp(-1.2, 1.2),
    );

    final ink = _fill(palette.ink);
    for (final e in const [_eyeL, _eyeR]) {
      final c = e + look;

      canvas.save();
      if (pose.eyes == FloEyes.sleepy) {
        // Half-lidded: clip the top of the eye away, then draw the lid across
        // the cut so it reads as a lid rather than a cropped circle.
        canvas.clipRect(
          Rect.fromLTRB(e.dx - 8, e.dy - 1.4, e.dx + 8, e.dy + 12),
        );
      }
      canvas.drawOval(
        Rect.fromCenter(center: c, width: rx * 2, height: ry * 2 * squash),
        ink,
      );
      canvas.restore();

      if (pose.eyes == FloEyes.sleepy) {
        canvas.drawLine(
          Offset(e.dx - 5.4, e.dy - 1.4),
          Offset(e.dx + 5.4, e.dy - 1.4),
          _stroke(3, palette.ink),
        );
      }

      if (squash > 0.55 &&
          pose.eyes != FloEyes.narrow &&
          pose.eyes != FloEyes.sleepy) {
        // Two catchlights: a large one high on the side the light comes from,
        // and a small one low and opposite. One alone reads as a sticker stuck
        // on a circle; the pair reads as a wet surface, which is most of what
        // makes an eye look alive.
        canvas.drawCircle(
          Offset(c.dx + 1.9, c.dy - 2.3),
          1.9,
          _fill(palette.light),
        );
        canvas.drawCircle(
          Offset(c.dx - 1.7, c.dy + 2.0),
          0.85,
          _fill(palette.light.withOpacity(0.55)),
        );
      }
    }
  }

  void _paintMouth(Canvas canvas) {
    final line = _stroke(3.2, palette.ink);
    switch (pose.mouth) {
      case FloMouth.smile:
        canvas.drawPath(
          Path()
            ..moveTo(43.5, _mouthY - 2)
            ..quadraticBezierTo(50, _mouthY + 5, 56.5, _mouthY - 2),
          line,
        );
      case FloMouth.grin:
        canvas.drawPath(
          Path()
            ..moveTo(42, _mouthY - 2.5)
            ..quadraticBezierTo(50, _mouthY + 7, 58, _mouthY - 2.5),
          _stroke(3.4, palette.ink),
        );
      case FloMouth.open:
        // Filled, so it still reads at 40px where a stroked opening closes up.
        canvas.drawPath(
          Path()
            ..moveTo(42, _mouthY - 3)
            ..quadraticBezierTo(50, _mouthY - 3, 58, _mouthY - 3)
            ..quadraticBezierTo(58, _mouthY + 8, 50, _mouthY + 8)
            ..quadraticBezierTo(42, _mouthY + 8, 42, _mouthY - 3)
            ..close(),
          _fill(palette.ink),
        );
      case FloMouth.flat:
        canvas.drawLine(Offset(44, _mouthY), Offset(56, _mouthY), line);
      case FloMouth.frown:
        canvas.drawPath(
          Path()
            ..moveTo(43.5, _mouthY + 3)
            ..quadraticBezierTo(50, _mouthY - 4.5, 56.5, _mouthY + 3),
          line,
        );
      case FloMouth.o:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(50, _mouthY + 0.5),
            width: 7.6,
            height: 9.6,
          ),
          _fill(palette.ink),
        );
      case FloMouth.smirk:
        canvas.drawPath(
          Path()
            ..moveTo(43, _mouthY - 1)
            ..quadraticBezierTo(47.5, _mouthY + 5, 58, _mouthY - 3.5),
          line,
        );
      case FloMouth.wobble:
        canvas.drawPath(
          Path()
            ..moveTo(43, _mouthY + 0.5)
            ..cubicTo(46, _mouthY - 2.5, 48, _mouthY + 3.5, 51, _mouthY + 0.5)
            ..cubicTo(53.5, _mouthY - 2, 55.5, _mouthY + 2, 57.5, _mouthY),
          line,
        );
    }
  }

  // ─── Arms ─────────────────────────────────────────────────────────────────

  void _paintArms(Canvas canvas) {
    // Both limbs rotate about their own shoulder. Rotating the whole mascot
    // instead is the shortcut that turns a wave into a wobble.
    final cheer = pose.clapping ? (frame.clap - 0.5) * 0.34 : 0.0;
    _rotatedArm(canvas, pose.armL, cheer);
    _rotatedArm(canvas, pose.armR, frame.armSwing - cheer, thumb: pose.thumb);
  }

  void _rotatedArm(
    Canvas canvas,
    FloArm arm,
    double angle, {
    bool thumb = false,
  }) {
    if (angle == 0) {
      _paintArm(canvas, arm, thumb: thumb);
      return;
    }
    canvas.save();
    canvas.translate(arm.from.dx, arm.from.dy);
    canvas.rotate(angle);
    canvas.translate(-arm.from.dx, -arm.from.dy);
    _paintArm(canvas, arm, thumb: thumb);
    canvas.restore();
  }

  void _paintArm(Canvas canvas, FloArm arm, {bool thumb = false}) {
    // A constant-width stroke with round caps, deliberately.
    //
    // Tapered limbs were tried and reverted. The principle is sound for an
    // organic character, but Flo is not one: the body is a flat 4.2-unit
    // outline and the hands are circles, so a limb that narrows toward the
    // wrist ends up thinner than the hand it joins — a stick with a ball on
    // it — and leaves a visible notch where it meets the shoulder. The round
    // cap merging into the hand is what makes the join read as one piece.
    canvas.drawPath(
      Path()
        ..moveTo(arm.from.dx, arm.from.dy)
        ..cubicTo(
            arm.c1.dx, arm.c1.dy, arm.c2.dx, arm.c2.dy, arm.to.dx, arm.to.dy),
      _stroke(5.4, palette.ink),
    );

    // The hand is wider than the limb that ends in it. At equal widths you get
    // a pin, which is how a raised arm and a thumbs-up became one drawing.
    final hand = arm.hand;
    canvas.drawCircle(hand, thumb ? 6.2 : 5.2, _fill(palette.ink));

    if (thumb) {
      // Canted out of the fist. Vertical, it continued the line of the
      // forearm and read as a lollipop.
      canvas.drawLine(
        Offset(hand.dx + 0.8, hand.dy - 4.2),
        Offset(hand.dx - 2.2, hand.dy - 10.6),
        _stroke(4.4, palette.ink),
      );
    }
  }

  // ─── Props ────────────────────────────────────────────────────────────────

  void _paintProp(Canvas canvas) {
    switch (pose.prop) {
      case FloProp.none:
        return;
      case FloProp.dots:
        _paintDots(canvas);
      case FloProp.zzz:
        _paintZzz(canvas);
      case FloProp.tear:
        _paintTear(canvas);
      case FloProp.sweat:
        _paintSweat(canvas);
      case FloProp.sparkles:
        _paintSparkles(canvas);
      case FloProp.question:
        _paintQuestion(canvas);
    }
  }

  void _paintDots(Canvas canvas) {
    const dots = [(88.0, 32.0, 2.4), (94.0, 23.0, 3.0), (88.0, 13.0, 3.8)];
    for (var i = 0; i < dots.length; i++) {
      final (x, y, r) = dots[i];
      final phase = (frame.propPhase + i * 0.22) % 1.0;
      final opacity = math.sin(phase * math.pi).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(x, y - phase * 3),
        r,
        _fill(palette.ink.withOpacity(opacity * 0.85)),
      );
    }
  }

  void _paintZzz(Canvas canvas) {
    // Three strokes rather than the letter 'z'. A painter that reaches for a
    // font family renders tofu on the first frame after a cold start.
    const zs = [(84.0, 32.0, 6.0), (90.0, 22.0, 7.5), (83.0, 11.0, 9.5)];
    for (var i = 0; i < zs.length; i++) {
      final (x, y, w) = zs[i];
      final phase = (frame.propPhase + i * 0.33) % 1.0;
      final opacity = math.sin(phase * math.pi).clamp(0.0, 1.0);
      final dy = y - phase * 4;
      canvas.drawPath(
        Path()
          ..moveTo(x, dy)
          ..lineTo(x + w, dy)
          ..lineTo(x, dy + w)
          ..lineTo(x + w, dy + w),
        _stroke(w * 0.30, palette.ink.withOpacity(opacity * 0.8)),
      );
    }
  }

  void _paintTear(Canvas canvas) {
    // Outboard of the left eye, clear of the mouth: at the mouth's x the tear
    // lands inside the frown and vanishes.
    final t = frame.propPhase;
    canvas.drawPath(
      _teardrop(Offset(31, 52 + t * 9), 4.6),
      _fill(palette.ink.withOpacity((1 - t).clamp(0.0, 1.0) * 0.9)),
    );
  }

  void _paintSweat(Canvas canvas) {
    // A bead at the temple: concern, not grief. The difference between an
    // error state and a bereavement.
    final t = frame.propPhase;
    canvas.drawPath(
      _teardrop(Offset(76, 30 + t * 7), 4.2),
      _fill(palette.ink.withOpacity((1 - t).clamp(0.0, 1.0) * 0.8)),
    );
  }

  Path _teardrop(Offset at, double h) => Path()
    ..moveTo(at.dx, at.dy - h)
    ..cubicTo(at.dx - h * 0.30, at.dy - h * 0.35, at.dx - h * 0.66,
        at.dy + h * 0.10, at.dx - h * 0.66, at.dy + h * 0.30)
    ..cubicTo(at.dx - h * 0.66, at.dy + h * 0.74, at.dx - h * 0.32, at.dy + h,
        at.dx, at.dy + h)
    ..cubicTo(at.dx + h * 0.32, at.dy + h, at.dx + h * 0.66, at.dy + h * 0.74,
        at.dx + h * 0.66, at.dy + h * 0.30)
    ..cubicTo(at.dx + h * 0.66, at.dy + h * 0.10, at.dx + h * 0.30,
        at.dy - h * 0.35, at.dx, at.dy - h)
    ..close();

  void _paintSparkles(Canvas canvas) {
    // Four-point stars popping on offset phases. Not confetti: confetti is a
    // particle system pretending to be a feeling.
    const stars = [
      (88.0, 20.0, 5.0),
      (13.0, 30.0, 3.8),
      (72.0, 3.0, 3.4),
      (27.0, 5.0, 4.2),
    ];
    for (var i = 0; i < stars.length; i++) {
      final (x, y, s) = stars[i];
      final phase = (frame.propPhase + i * 0.25) % 1.0;
      final pop = math.sin(phase * math.pi).clamp(0.0, 1.0);
      if (pop < 0.02) continue;
      canvas.drawPath(
        _star(Offset(x, y), s * (0.55 + pop * 0.45)),
        _fill(palette.ink.withOpacity(pop * 0.9)),
      );
    }
  }

  Path _star(Offset c, double r) {
    const waist = 0.26;
    return Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * waist, c.dy - r * waist, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + r * waist, c.dy + r * waist, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * waist, c.dy + r * waist, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * waist, c.dy - r * waist, c.dx, c.dy - r)
      ..close();
  }

  void _paintQuestion(Canvas canvas) {
    // Bobs rather than pulses: a question mark that throbs reads as an alarm.
    final bob = math.sin(frame.propPhase * math.pi * 2) * 1.6;
    canvas.save();
    canvas.translate(0, bob);
    canvas.drawPath(
      Path()
        ..moveTo(85, 20)
        ..cubicTo(85, 13.6, 95.5, 13.6, 95.5, 20)
        ..cubicTo(95.5, 24.4, 90.4, 24.6, 90.4, 28.8),
      _stroke(3.4, palette.ink.withOpacity(0.9)),
    );
    canvas.drawCircle(
      const Offset(90.4, 33.8),
      2.1,
      _fill(palette.ink.withOpacity(0.9)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(FloPainter old) =>
      old.pose != pose ||
      old.frame != frame ||
      old.palette != palette ||
      old.showDetail != showDetail;
}
