import 'dart:ui';

/// Flo's pose vocabulary — what the character is *doing*, with no reference to
/// how it moves. [FloRig] owns the movement; this file owns the drawing.
///
/// ## Why the character is built this way
///
/// The first pass was a rounded rectangle with dot-on-a-stick arms, two
/// detached ellipses for feet and a heavy ruled bar across the forehead. That
/// is the generic-generated-mascot silhouette: noodle limbs, floating shadow
/// blobs, no shoulders, no brows, and an interior element sitting exactly where
/// eyebrows belong so every mood read as mildly annoyed.
///
/// What changed, and why each change is here:
///
/// * **Brows.** The single biggest expression lever, and the thing the first
///   pass had none of. Eleven moods differing only by a mouth curve all read as
///   the same face. Brows are per-side ([FloBrows]) so Flo can be quizzical,
///   which a symmetric face cannot be.
/// * **Feet that connect.** Legs from the bottom edge into solid shoes,
///   replacing two translucent ovals that read as a shadow the body was
///   hovering over. A mascot that floats is a PNG; one that stands is a
///   character.
/// * **Shoulders.** Arms leave the body at a fixed point on the edge and taper
///   into a hand wider than the limb, rather than emerging from behind the
///   silhouette as a hairline.
/// * **The paper is doing the work.** The fold, one ruled margin down the left
///   and two writing lines at the foot are what make Flo an exam script rather
///   than a rounded rectangle with a face. They are the identity; they stay
///   fixed in every pose and every state.
///
/// Grid is 100 x 116. Body occupies x 16..84, y 8..90; legs and shoes run to
/// y 109; raised arms and props use the space above and beside the head.

// ─── Face parts ─────────────────────────────────────────────────────────────

enum FloEyes {
  /// The default. Round, alert.
  open,

  /// Bigger, for surprise and excitement.
  wide,

  /// Squashed vertically: sceptical, unconvinced, confused.
  narrow,

  /// Half-lidded, tired or unimpressed.
  sleepy,

  /// Upward arcs: the classic happy eye.
  squint,

  /// Downward arcs: asleep.
  closed,
}

/// One brow, as a pair of vertical offsets from the brow baseline. Negative is
/// up. The inner end is the one nearer the nose.
class FloBrow {
  final double inner;
  final double outer;

  const FloBrow(this.inner, this.outer);

  /// Resting.
  static const flat = FloBrow(0, 0);

  /// Both ends lifted: open, friendly, listening.
  static const raised = FloBrow(-2.4, -2.6);

  /// Outer end lifted higher than the inner: warm, pleased.
  static const happy = FloBrow(-1.0, -2.8);

  /// Inner ends lifted, outer dropped — the universal shape for concern. Do
  /// not substitute a frown for this; the mouth alone reads as a pout.
  static const worried = FloBrow(-3.2, 1.6);

  /// Inner ends dropped: focused, determined.
  static const focused = FloBrow(1.8, -1.4);

  /// Way up. Surprise only, or it stops meaning anything.
  static const shocked = FloBrow(-4.6, -4.4);
}

class FloBrows {
  final FloBrow left;
  final FloBrow right;

  const FloBrows(this.left, this.right);
  const FloBrows.both(FloBrow b)
      : left = b,
        right = b;

  static const flat = FloBrows.both(FloBrow.flat);
  static const raised = FloBrows.both(FloBrow.raised);
  static const happy = FloBrows.both(FloBrow.happy);
  static const worried = FloBrows.both(FloBrow.worried);
  static const focused = FloBrows.both(FloBrow.focused);
  static const shocked = FloBrows.both(FloBrow.shocked);

  /// One up, one flat. The only honest way to draw "I do not follow".
  static const quizzical = FloBrows(FloBrow.flat, FloBrow(-3.4, -3.6));
}

enum FloMouth {
  /// A modest curve. The resting mouth.
  smile,

  /// Wider and deeper.
  grin,

  /// Filled and open. Excitement, celebration.
  open,

  /// A straight line: neutral, concentrating.
  flat,

  /// Turned down.
  frown,

  /// A small round opening. Surprise.
  o,

  /// Asymmetric. Confidence, or a wry acknowledgement.
  smirk,

  /// A soft wave — uncertain, not sad.
  wobble,
}

// ─── Limbs ──────────────────────────────────────────────────────────────────

/// A limb: a cubic from the shoulder, and the centre of the hand at its end.
class FloArm {
  final Offset from;
  final Offset c1;
  final Offset c2;
  final Offset to;
  final Offset hand;

  const FloArm(this.from, this.c1, this.c2, this.to, this.hand);
}

class FloArms {
  FloArms._();

  /// Hanging. Both shoulders sit at y=58, below the face and above the ruled
  /// lines, so the arms never cross anything that carries meaning.
  static const restL = FloArm(
    Offset(16, 58),
    Offset(9, 61),
    Offset(6, 67),
    Offset(7, 72),
    Offset(6.5, 75.5),
  );
  static const restR = FloArm(
    Offset(84, 58),
    Offset(91, 61),
    Offset(94, 67),
    Offset(93, 72),
    Offset(93.5, 75.5),
  );

  /// Straight up, clearing the top of the head.
  static const upL = FloArm(
    Offset(16, 54),
    Offset(8, 48),
    Offset(4, 34),
    Offset(5, 24),
    Offset(5, 19),
  );
  static const upR = FloArm(
    Offset(84, 54),
    Offset(92, 48),
    Offset(96, 34),
    Offset(95, 24),
    Offset(95, 19),
  );

  /// Out and up, palm forward: the greeting.
  static const waveR = FloArm(
    Offset(84, 55),
    Offset(92, 50),
    Offset(96, 42),
    Offset(96, 33),
    Offset(96, 28),
  );

  /// Folded up to the cheek: thinking.
  static const thinkR = FloArm(
    Offset(84, 62),
    Offset(90, 57),
    Offset(91, 49),
    Offset(87, 44),
    Offset(84.5, 41),
  );

  /// A shrug — elbow out, hand turned up. Confusion.
  static const shrugL = FloArm(
    Offset(16, 58),
    Offset(8, 58),
    Offset(4, 62),
    Offset(5, 66),
    Offset(5, 69.5),
  );
  static const shrugR = FloArm(
    Offset(84, 58),
    Offset(92, 58),
    Offset(96, 62),
    Offset(95, 66),
    Offset(95, 69.5),
  );
}

// ─── Props ──────────────────────────────────────────────────────────────────

enum FloProp {
  none,

  /// Three dots rising beside the head.
  dots,

  /// Drifting z's.
  zzz,

  /// One tear on the cheek.
  tear,

  /// A bead of sweat at the temple. Error, not sadness.
  sweat,

  /// Four-point stars popping around the head.
  sparkles,

  /// A question mark.
  question,
}

// ─── Pose ───────────────────────────────────────────────────────────────────

class FloPose {
  final FloEyes eyes;
  final FloBrows brows;
  final FloMouth mouth;
  final FloArm armL;
  final FloArm armR;
  final FloProp prop;

  /// Arms drawn over the sheet instead of behind it.
  final bool armsInFront;

  /// Two soft ovals on the cheeks. Warmth only — never the default.
  final bool blush;

  /// The raised fist gets a thumb.
  final bool thumb;

  /// Both raised arms swing in and out together — cheering.
  ///
  /// Applause in front of the chest was tried twice and does not work on this
  /// body: the shoulders sit 68 units apart on the sheet's edges, so two hands
  /// meeting in the middle drag a wide arc across the front and read as a
  /// hammock slung under the face. Overhead the arms disappear behind the
  /// sheet instead. Swinging the raised arms is the gesture this silhouette
  /// can actually make.
  final bool clapping;

  /// A resting tilt, in radians. Curiosity and confusion live here.
  final double tilt;

  const FloPose({
    this.eyes = FloEyes.open,
    this.brows = FloBrows.flat,
    this.mouth = FloMouth.smile,
    this.armL = FloArms.restL,
    this.armR = FloArms.restR,
    this.prop = FloProp.none,
    this.armsInFront = false,
    this.blush = false,
    this.thumb = false,
    this.clapping = false,
    this.tilt = 0,
  });
}
