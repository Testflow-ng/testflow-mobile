import 'flo_pose.dart';

/// What Flo is doing, in product terms. This is the only vocabulary a screen
/// should need — no screen picks eyes, brows or arm poses directly.
///
/// Each state answers one question: *what is the app telling the student right
/// now?* The pose and the motion follow from that, in one place, so the same
/// situation always produces the same Flo.
enum FloState {
  /// Present, not saying anything. Breathes and looks around.
  idle,

  /// Hello. Waves once, then settles. Onboarding, welcome, first run.
  greeting,

  /// Pleased. Warmer than [idle], no gesture.
  happy,

  /// Both arms up. Big moments only.
  excited,

  /// Considering something. Hand to the cheek, eyes up, dots.
  thinking,

  /// Working on it. Reads as [thinking] with no personality attached, because
  /// a loading state is about the app, not about Flo.
  loading,

  /// It worked. A thumbs-up and a hop.
  success,

  /// Something failed. Concerned, not sad — a failed request is not a
  /// bereavement, and a mascot that mourns a 500 is exhausting.
  error,

  /// Does not understand. Head tilt, one brow, a shrug.
  confused,

  /// Genuinely disappointing news. A low score, a lost streak.
  sad,

  /// Applause. Reserved for the end of something.
  celebration,

  /// Nothing here yet. Asleep, with z's.
  sleeping,
}

/// How a state moves. Separate from [FloState] because several states share a
/// motion — [FloState.thinking] and [FloState.loading] differ in face, not in
/// how the body behaves.
enum FloMotion {
  /// No motion at all. Reduced-motion, and small inline sizes.
  still,

  /// Breathe and glance around. The baseline.
  idle,

  /// One decaying wave from the raised arm, every few seconds.
  wave,

  /// Repeated hops with a crouch before each one.
  hop,

  /// A single hop on entry, then idle. For one-shot good news.
  pop,

  /// Slow breath, upward glances, rising dots.
  ponder,

  /// A double head-shake every few seconds.
  shake,

  /// Sits low, breathes slowly, sighs occasionally.
  slump,

  /// A slow curious sway.
  sway,

  /// Bouncing and clapping.
  cheer,

  /// Deep slow breathing.
  sleep,
}

class FloBehaviour {
  final FloPose pose;
  final FloMotion motion;

  const FloBehaviour(this.pose, this.motion);
}

/// The single source of truth for what each state looks like and how it moves.
const Map<FloState, FloBehaviour> floBehaviours = {
  FloState.idle: FloBehaviour(
    FloPose(eyes: FloEyes.open, brows: FloBrows.flat, mouth: FloMouth.smile),
    FloMotion.idle,
  ),
  FloState.greeting: FloBehaviour(
    FloPose(
      eyes: FloEyes.squint,
      brows: FloBrows.happy,
      mouth: FloMouth.grin,
      armR: FloArms.waveR,
      blush: true,
    ),
    FloMotion.wave,
  ),
  FloState.happy: FloBehaviour(
    FloPose(
      eyes: FloEyes.squint,
      brows: FloBrows.happy,
      mouth: FloMouth.grin,
      blush: true,
    ),
    FloMotion.idle,
  ),
  FloState.excited: FloBehaviour(
    FloPose(
      eyes: FloEyes.wide,
      brows: FloBrows.raised,
      mouth: FloMouth.open,
      armL: FloArms.upL,
      armR: FloArms.upR,
      blush: true,
      prop: FloProp.sparkles,
    ),
    FloMotion.hop,
  ),
  FloState.thinking: FloBehaviour(
    FloPose(
      eyes: FloEyes.open,
      brows: FloBrows.quizzical,
      mouth: FloMouth.flat,
      armR: FloArms.thinkR,
      prop: FloProp.dots,
      tilt: -0.05,
    ),
    FloMotion.ponder,
  ),
  FloState.loading: FloBehaviour(
    FloPose(
      eyes: FloEyes.open,
      brows: FloBrows.flat,
      mouth: FloMouth.flat,
      prop: FloProp.dots,
    ),
    FloMotion.ponder,
  ),
  FloState.success: FloBehaviour(
    FloPose(
      eyes: FloEyes.squint,
      brows: FloBrows.happy,
      mouth: FloMouth.grin,
      armR: FloArms.upR,
      thumb: true,
      blush: true,
    ),
    FloMotion.pop,
  ),
  FloState.error: FloBehaviour(
    FloPose(
      eyes: FloEyes.narrow,
      brows: FloBrows.worried,
      mouth: FloMouth.wobble,
      prop: FloProp.sweat,
    ),
    FloMotion.shake,
  ),
  FloState.confused: FloBehaviour(
    FloPose(
      eyes: FloEyes.narrow,
      brows: FloBrows.quizzical,
      mouth: FloMouth.wobble,
      armL: FloArms.shrugL,
      armR: FloArms.shrugR,
      prop: FloProp.question,
      tilt: 0.11,
    ),
    FloMotion.sway,
  ),
  FloState.sad: FloBehaviour(
    FloPose(
      eyes: FloEyes.sleepy,
      brows: FloBrows.worried,
      mouth: FloMouth.frown,
      prop: FloProp.tear,
    ),
    FloMotion.slump,
  ),
  FloState.celebration: FloBehaviour(
    FloPose(
      eyes: FloEyes.squint,
      brows: FloBrows.happy,
      mouth: FloMouth.open,
      armL: FloArms.upL,
      armR: FloArms.upR,
      clapping: true,
      blush: true,
      prop: FloProp.sparkles,
    ),
    FloMotion.cheer,
  ),
  FloState.sleeping: FloBehaviour(
    FloPose(
      eyes: FloEyes.closed,
      brows: FloBrows.flat,
      mouth: FloMouth.smile,
      prop: FloProp.zzz,
    ),
    FloMotion.sleep,
  ),
};
