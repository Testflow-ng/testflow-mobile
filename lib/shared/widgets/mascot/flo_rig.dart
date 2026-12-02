import 'dart:math' as math;

import 'flo_state.dart';

/// One frame of Flo's movement. Everything the painter needs to know that is
/// not in the pose.
///
/// Units are the drawing grid's, not pixels, so a frame is size-independent.
class FloFrame {
  /// Vertical offset. Positive is down.
  final double bodyY;

  /// Extra tilt on top of the pose's resting tilt, radians.
  final double tilt;

  /// Vertical scale. Volume is preserved on the horizontal, so 1.04 tall is
  /// also slightly narrow.
  final double stretch;

  /// The face's offset from the body. Non-zero because the face lags the body
  /// rather than being welded to it.
  final double faceDx;
  final double faceDy;

  /// Where the pupils are pointed, in units from centre.
  final double lookX;
  final double lookY;

  /// 0 = eyes open, 1 = lids shut.
  final double blink;

  /// Extra brow lift, for reactions on top of the pose's brows.
  final double browLift;

  /// Right arm rotation about the shoulder, radians.
  final double armSwing;

  /// 0..1, how far the clapping hands have closed.
  final double clap;

  /// 0..1 loop for dots, z's, sparkles.
  final double propPhase;

  const FloFrame({
    this.bodyY = 0,
    this.tilt = 0,
    this.stretch = 1,
    this.faceDx = 0,
    this.faceDy = 0,
    this.lookX = 0,
    this.lookY = 0,
    this.blink = 0,
    this.browLift = 0,
    this.armSwing = 0,
    this.clap = 0,
    this.propPhase = 0,
  });

  static const still = FloFrame();

  // Value equality so the painter can skip repainting a frame that did not
  // move — a settled Flo costs one comparison, not a repaint.
  @override
  bool operator ==(Object other) =>
      other is FloFrame &&
      other.bodyY == bodyY &&
      other.tilt == tilt &&
      other.stretch == stretch &&
      other.faceDx == faceDx &&
      other.faceDy == faceDy &&
      other.lookX == lookX &&
      other.lookY == lookY &&
      other.blink == blink &&
      other.browLift == browLift &&
      other.armSwing == armSwing &&
      other.clap == clap &&
      other.propPhase == propPhase;

  @override
  int get hashCode => Object.hash(bodyY, tilt, stretch, faceDx, faceDy, lookX,
      lookY, blink, browLift, armSwing, clap, propPhase);
}

/// A critically-ish damped spring. Every position in the rig runs through one
/// of these rather than being assigned directly, which is where the
/// acceleration and deceleration come from — a `sin(t)` has neither, and that
/// is exactly what makes a looped mascot read as mechanical.
class _Spring {
  double value;
  double velocity = 0;
  double target;
  final double stiffness;
  final double damping;

  _Spring(
      {this.value = 0,
      double? target,
      required this.stiffness,
      required this.damping})
      : target = target ?? value;

  void step(double dt) {
    // Sub-stepped so a dropped frame cannot blow the integrator up.
    const maxStep = 1 / 120;
    var remaining = dt;
    while (remaining > 0) {
      final h = math.min(maxStep, remaining);
      final a = stiffness * (target - value) - damping * velocity;
      velocity += a * h;
      value += velocity * h;
      remaining -= h;
    }
  }

  void impulse(double v) => velocity += v;
}

/// Drives [FloFrame] from elapsed time.
///
/// The rig is deliberately not a set of `AnimationController`s running curves.
/// Curves restart identically every loop, which the eye reads as a machine.
/// Here the breath is asymmetric, blinks and glances are scheduled at random
/// intervals, hops are preceded by a crouch, and the face trails the body — so
/// no two seconds of Flo are ever quite the same.
class FloRig {
  FloRig({required FloMotion motion, int seed = 7})
      : _motion = motion,
        _random = math.Random(seed) {
    _scheduleBlink();
    _scheduleLook();
    _enter(motion);
  }

  final math.Random _random;
  FloMotion _motion;

  final _body = _Spring(stiffness: 220, damping: 17);
  final _tilt = _Spring(stiffness: 150, damping: 14);
  final _lookX = _Spring(stiffness: 95, damping: 15);
  final _lookY = _Spring(stiffness: 95, damping: 15);
  final _brow = _Spring(stiffness: 180, damping: 18);
  final _clap = _Spring(stiffness: 260, damping: 20);

  double _time = 0;
  double _breath = 0;

  double _armSwing = 0;
  double _armSwingT = double.infinity;

  double _nextBlink = 0;
  double _blinkT = double.infinity;
  bool _doubleBlink = false;

  double _nextLook = 0;
  double _nextBeat = 0;
  double _reactionUntil = -1;

  FloMotion get motion => _motion;

  /// True once nothing is moving and nothing is scheduled — the widget stops
  /// its ticker on this, so a still Flo costs nothing per frame.
  bool get isSettled =>
      _motion == FloMotion.still &&
      _body.velocity.abs() < 0.01 &&
      _tilt.velocity.abs() < 0.001 &&
      _blinkT.isInfinite &&
      _reactionUntil < _time;

  void setMotion(FloMotion motion) {
    if (motion == _motion) return;
    _motion = motion;
    _enter(motion);
  }

  void _enter(FloMotion motion) {
    _nextBeat = _time + 0.15;
    _armSwingT = double.infinity;
    switch (motion) {
      case FloMotion.pop:
        // Anticipation first: the crouch is what makes the hop land.
        _body.target = 3.0;
        _nextBeat = _time + 0.13;
      case FloMotion.slump:
        _body.target = 2.0;
      case FloMotion.hop || FloMotion.cheer:
        _body.target = 0;
        _nextBeat = _time + 0.2;
      case FloMotion.wave:
        _nextBeat = _time + 0.35;
      default:
        _body.target = 0;
    }
  }

  /// A tap. Flo notices: a small jump, brows up, and a beat of attention.
  void react() {
    _body.impulse(-52);
    _brow.target = -2.4;
    _tilt.impulse(_random.nextBool() ? 1.4 : -1.4);
    _reactionUntil = _time + 0.8;
    _nextBlink = _time + 0.35;
  }

  FloFrame update(double dt) {
    // Clamped so a backgrounded app does not resume with one enormous step.
    dt = dt.clamp(0.0, 0.05);
    _time += dt;

    _breathe(dt);
    _blinkStep(dt);
    _lookStep(dt);
    _beat();
    _armStep(dt);

    if (_reactionUntil >= 0 && _time > _reactionUntil) {
      _brow.target = 0;
      _reactionUntil = -1;
    }

    _body.step(dt);
    _tilt.step(dt);
    _lookX.step(dt);
    _lookY.step(dt);
    _brow.step(dt);
    _clap.step(dt);

    // Follow-through: the face trails the body. When the body launches upward
    // the face is still on its way, so it sits low for a moment and catches up
    // after the peak. Two lines, and the single biggest reason this stops
    // looking like a sprite being translated.
    final lag = (-_body.velocity * 0.014).clamp(-1.6, 1.6);

    // Squash and stretch, volume-preserving: fast up is tall and narrow, the
    // landing is short and wide.
    final stretch = (1 - _body.velocity * 0.0016).clamp(0.90, 1.10);

    return FloFrame(
      bodyY: _body.value + _breathOffset,
      tilt: _tilt.value * 0.01,
      stretch: stretch * _breathStretch,
      faceDx: _lookX.value * 0.5,
      faceDy: lag + _lookY.value * 0.35,
      lookX: _lookX.value,
      lookY: _lookY.value,
      blink: _blink,
      browLift: _brow.value,
      armSwing: _armSwing,
      clap: _clap.value,
      propPhase: _propPhase,
    );
  }

  // ─── Breath ───────────────────────────────────────────────────────────────

  double _breathOffset = 0;
  double _breathStretch = 1;

  void _breathe(double dt) {
    // Period and depth by state: asleep is slow and deep, thinking is shallow.
    final (period, depth) = switch (_motion) {
      FloMotion.sleep => (4.6, 1.8),
      FloMotion.slump => (4.0, 0.7),
      FloMotion.ponder => (3.4, 0.6),
      FloMotion.still => (0.0, 0.0),
      _ => (3.0, 0.8),
    };
    if (period == 0) {
      _breathOffset = 0;
      _breathStretch = 1;
      return;
    }

    _breath = (_breath + dt / period) % 1.0;

    // Real breathing is not a sine: the intake is quick, the release is long.
    // 38/62, both eased, and the difference is audible even though nobody
    // consciously sees it.
    const inhale = 0.38;
    final e = _breath < inhale
        ? _easeOutSine(_breath / inhale)
        : 1 - _easeInOutSine((_breath - inhale) / (1 - inhale));

    _breathOffset = -e * depth;
    _breathStretch = 1 + e * 0.012;
  }

  // ─── Blink ────────────────────────────────────────────────────────────────

  double _blink = 0;

  void _scheduleBlink() {
    _nextBlink = _time + 2.2 + _random.nextDouble() * 4.0;
  }

  void _blinkStep(double dt) {
    if (_motion == FloMotion.sleep || _motion == FloMotion.still) {
      _blink = 0;
      _blinkT = double.infinity;
      return;
    }

    if (_blinkT.isInfinite) {
      if (_time >= _nextBlink) {
        _blinkT = 0;
        _doubleBlink = _random.nextDouble() < 0.22;
      } else {
        _blink = 0;
        return;
      }
    }

    _blinkT += dt;
    // Shutting is faster than opening, the way an eyelid actually works, with
    // a hold at the bottom. The hold is not cosmetic: without it a 55ms close
    // sampled at 60fps peaked at 0.86 and never crossed the threshold where
    // the painter swaps in the closed lid, so Flo's eyes squashed but never
    // shut. Two frames of hold guarantees the lid is drawn at any frame rate.
    const close = 0.06, hold = 0.035, open = 0.11;
    if (_blinkT < close) {
      _blink = _easeInSine(_blinkT / close);
    } else if (_blinkT < close + hold) {
      _blink = 1;
    } else if (_blinkT < close + hold + open) {
      _blink = 1 - _easeOutSine((_blinkT - close - hold) / open);
    } else if (_doubleBlink && _blinkT < close + hold + open + 0.12) {
      _blink = 0;
    } else if (_doubleBlink) {
      _doubleBlink = false;
      _blinkT = 0;
    } else {
      _blink = 0;
      _blinkT = double.infinity;
      _scheduleBlink();
    }
  }

  // ─── Glances ──────────────────────────────────────────────────────────────

  void _scheduleLook() {
    _nextLook = _time + 2.4 + _random.nextDouble() * 4.2;
  }

  void _lookStep(double dt) {
    if (_motion == FloMotion.sleep || _motion == FloMotion.still) return;
    if (_time < _nextLook) return;

    // A third of glances come back to centre, so Flo is not permanently
    // scanning the room.
    if (_random.nextDouble() < 0.34) {
      _lookX.target = 0;
      _lookY.target = 0;
    } else {
      _lookX.target = (_random.nextDouble() * 2 - 1) * 1.5;
      // Thinking looks up. Sadness looks down. Everything else looks about.
      _lookY.target = switch (_motion) {
        FloMotion.ponder => -0.9 - _random.nextDouble() * 0.5,
        FloMotion.slump => 0.6 + _random.nextDouble() * 0.5,
        _ => (_random.nextDouble() * 2 - 1) * 0.8,
      };
    }
    _scheduleLook();
  }

  // ─── Beats ────────────────────────────────────────────────────────────────

  /// The scheduled impulses that make up each motion. Impulses rather than
  /// keyframes: a spring absorbs them, so the result overshoots and settles
  /// like a body instead of arriving exactly on a curve.
  void _beat() {
    if (_time < _nextBeat) return;

    switch (_motion) {
      case FloMotion.hop:
        _body.impulse(-118);
        _nextBeat = _time + 0.9 + _random.nextDouble() * 0.25;

      case FloMotion.pop:
        // The crouch set on entry has landed; launch, then hand over to idle.
        _body.target = 0;
        _body.impulse(-150);
        _motion = FloMotion.idle;
        _nextBeat = _time + 1;

      case FloMotion.cheer:
        _body.impulse(-72);
        _clap.target = _clap.target > 0.5 ? 0 : 1;
        _nextBeat = _time + 0.34;

      case FloMotion.wave:
        _armSwingT = 0;
        _nextBeat = _time + 2.8 + _random.nextDouble() * 1.6;

      case FloMotion.shake:
        _tilt.impulse(9);
        _nextBeat = _time + 0.16;
        // Two shakes, then a long pause: a head-shake on a loop is a tic.
        if (_random.nextDouble() < 0.4) _nextBeat = _time + 2.6;

      case FloMotion.sway:
        _tilt.target = _tilt.target.abs() < 0.5 ? 2.6 : -_tilt.target;
        _nextBeat = _time + 1.9 + _random.nextDouble() * 0.6;

      case FloMotion.slump:
        // An occasional sigh: a slow lift and a slower drop.
        _body.impulse(-14);
        _nextBeat = _time + 4.5 + _random.nextDouble() * 3;

      case FloMotion.idle:
        // A tiny shift of weight, rarely. Stillness with nothing at all in it
        // reads as a paused video.
        _body.impulse(-7);
        _nextBeat = _time + 5 + _random.nextDouble() * 5;

      case FloMotion.ponder || FloMotion.sleep || FloMotion.still:
        _nextBeat = _time + 3;
    }
  }

  void _armStep(double dt) {
    if (_armSwingT.isInfinite) {
      _armSwing = 0;
      return;
    }
    _armSwingT += dt;
    // A decaying oscillation, not a sine loop: the wave starts big and dies
    // out, which is what a hand does.
    _armSwing = 0.30 * math.exp(-2.6 * _armSwingT) * math.sin(_armSwingT * 13);
    if (_armSwingT > 1.6) {
      _armSwingT = double.infinity;
      _armSwing = 0;
    }
  }

  double get _propPhase => switch (_motion) {
        FloMotion.sleep => (_time / 3.4) % 1.0,
        FloMotion.cheer || FloMotion.hop => (_time / 1.1) % 1.0,
        _ => (_time / 2.0) % 1.0,
      };

  static double _easeOutSine(double t) => math.sin(t * math.pi / 2);
  static double _easeInSine(double t) => 1 - math.cos(t * math.pi / 2);
  static double _easeInOutSine(double t) => 0.5 - math.cos(t * math.pi) / 2;
}
