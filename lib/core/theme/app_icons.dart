import 'package:flutter/widgets.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// TestFlow's icon system, on Phosphor.
///
/// Material Symbols were doing the app no favours: every Android app on the
/// student's phone already wears them, so the icons carried no brand and, worse,
/// the `_rounded` and `_outlined` variants had been mixed screen by screen — a
/// filled house next to a hairline envelope. Phosphor gives one drawing at six
/// weights, which is what makes a consistent set possible at all.
///
/// **Three weights, three jobs. Nothing else.**
///
/// * [AppIcons] — Regular. Every inline icon: buttons, fields, list rows,
///   toolbars. 1.5px stroke at 24px, which is lighter than Material and lets
///   the text hold the hierarchy instead of the iconography.
/// * [AppIconsSolid] — Fill. Status and state only: the selected bookmark, the
///   lit streak, a passed check. Fill means "this is on", never decoration.
/// * [AppIconsDuo] — Duotone. Feature and empty-state icons at 28px and up,
///   drawn with [PhosphorIcon] so the secondary shape renders at low opacity.
///   Two tones give a hero icon depth without reaching for a gradient. **Must**
///   be rendered by [PhosphorIcon] — a plain `Icon` drops the second tone.
///
/// Names here are the app's vocabulary, not Phosphor's: screens ask for
/// `AppIcons.streak`, so re-drawing what a streak looks like is one edit here.
class AppIcons {
  AppIcons._();

  // ─── Navigation ───────────────────────────────────────────────────────────
  static const home = PhosphorIconsRegular.house;
  static const practice = PhosphorIconsRegular.bookOpenText;
  static const progress = PhosphorIconsRegular.chartLineUp;
  static const leaderboard = PhosphorIconsRegular.ranking;
  static const profile = PhosphorIconsRegular.userCircle;
  static const history = PhosphorIconsRegular.clockCounterClockwise;
  static const subjects = PhosphorIconsRegular.gridFour;

  // ─── Movement ─────────────────────────────────────────────────────────────
  static const back = PhosphorIconsRegular.arrowLeft;
  static const forward = PhosphorIconsRegular.arrowRight;
  static const next = PhosphorIconsRegular.caretRight;
  static const previous = PhosphorIconsRegular.caretLeft;
  static const close = PhosphorIconsRegular.x;
  static const external = PhosphorIconsRegular.arrowUpRight;
  static const refresh = PhosphorIconsRegular.arrowClockwise;
  static const more = PhosphorIconsRegular.dotsThreeOutline;

  // ─── Exam runtime ─────────────────────────────────────────────────────────
  static const exam = PhosphorIconsRegular.exam;
  static const timer = PhosphorIconsRegular.timer;
  static const clock = PhosphorIconsRegular.clock;
  static const calculator = PhosphorIconsRegular.calculator;
  static const palette = PhosphorIconsRegular.gridFour;
  static const flag = PhosphorIconsRegular.flagBanner;
  static const bookmark = PhosphorIconsRegular.bookmarkSimple;
  static const pin = PhosphorIconsRegular.pushPin;
  static const start = PhosphorIconsRegular.play;
  static const resume = PhosphorIconsRegular.playCircle;
  static const submit = PhosphorIconsRegular.paperPlaneTilt;
  static const clear = PhosphorIconsRegular.arrowCounterClockwise;
  static const textSize = PhosphorIconsRegular.textAa;
  static const answered = PhosphorIconsRegular.listChecks;

  // ─── Result and analytics ─────────────────────────────────────────────────
  static const score = PhosphorIconsRegular.percent;
  static const accuracy = PhosphorIconsRegular.target;
  static const speed = PhosphorIconsRegular.gauge;
  static const streak = PhosphorIconsRegular.fire;
  static const trophy = PhosphorIconsRegular.trophy;
  static const medal = PhosphorIconsRegular.medal;
  static const trendUp = PhosphorIconsRegular.trendUp;
  static const trendDown = PhosphorIconsRegular.trendDown;
  static const chart = PhosphorIconsRegular.chartBar;
  static const insights = PhosphorIconsRegular.chartLineUp;

  // ─── Account and auth ─────────────────────────────────────────────────────
  static const email = PhosphorIconsRegular.envelopeSimple;
  static const emailOpen = PhosphorIconsRegular.envelopeOpen;
  static const username = PhosphorIconsRegular.at;
  static const password = PhosphorIconsRegular.lock;
  static const passwordReset = PhosphorIconsRegular.key;
  static const user = PhosphorIconsRegular.user;
  static const showPassword = PhosphorIconsRegular.eye;
  static const hidePassword = PhosphorIconsRegular.eyeSlash;
  static const verified = PhosphorIconsRegular.sealCheck;
  static const signOut = PhosphorIconsRegular.signOut;
  static const school = PhosphorIconsRegular.graduationCap;
  static const idCard = PhosphorIconsRegular.identificationBadge;

  // ─── Settings and shell ───────────────────────────────────────────────────
  static const settings = PhosphorIconsRegular.gearSix;
  static const tune = PhosphorIconsRegular.slidersHorizontal;
  static const notifications = PhosphorIconsRegular.bell;
  static const darkMode = PhosphorIconsRegular.moon;
  static const privacy = PhosphorIconsRegular.shieldCheck;
  static const terms = PhosphorIconsRegular.fileText;
  static const support = PhosphorIconsRegular.headset;
  static const edit = PhosphorIconsRegular.notePencil;
  static const search = PhosphorIconsRegular.magnifyingGlass;
  static const copy = PhosphorIconsRegular.copySimple;
  static const share = PhosphorIconsRegular.shareNetwork;
  static const language = PhosphorIconsRegular.translate;
  static const lightMode = PhosphorIconsRegular.sun;
  static const star = PhosphorIconsRegular.star;
  static const deleteAccount = PhosphorIconsRegular.trash;

  // ─── Feedback ─────────────────────────────────────────────────────────────
  static const check = PhosphorIconsRegular.check;
  static const success = PhosphorIconsRegular.checkCircle;
  static const error = PhosphorIconsRegular.warningCircle;
  static const info = PhosphorIconsRegular.info;
  static const help = PhosphorIconsRegular.question;
  static const offline = PhosphorIconsRegular.cloudSlash;
  // Offline downloads. `download` is the action, `downloaded` the state, and
  // `syncing` the queue on its way back up.
  static const download = PhosphorIconsRegular.downloadSimple;
  static const downloaded = PhosphorIconsRegular.checkCircle;
  static const syncing = PhosphorIconsRegular.cloudArrowUp;
  static const storage = PhosphorIconsRegular.hardDrives;
  static const quote = PhosphorIconsRegular.quotes;
  static const launch = PhosphorIconsRegular.rocketLaunch;
  static const spark = PhosphorIconsRegular.sparkle;
  static const plus = PhosphorIconsRegular.plus;
  static const minus = PhosphorIconsRegular.minus;
}

/// Fill weight. State, never decoration: a filled icon says "this one is on".
class AppIconsSolid {
  AppIconsSolid._();

  static const home = PhosphorIconsFill.house;
  static const practice = PhosphorIconsFill.bookOpenText;
  static const progress = PhosphorIconsFill.chartLineUp;
  static const leaderboard = PhosphorIconsFill.ranking;
  static const profile = PhosphorIconsFill.userCircle;
  static const history = PhosphorIconsFill.clockCounterClockwise;

  static const bookmark = PhosphorIconsFill.bookmarkSimple;
  static const pin = PhosphorIconsFill.pushPin;
  static const streak = PhosphorIconsFill.fire;
  static const trophy = PhosphorIconsFill.trophy;
  static const medal = PhosphorIconsFill.medal;
  static const verified = PhosphorIconsFill.sealCheck;
  static const success = PhosphorIconsFill.checkCircle;
  static const error = PhosphorIconsFill.warningCircle;
  static const star = PhosphorIconsFill.circle;
  static const user = PhosphorIconsFill.user;
  static const play = PhosphorIconsFill.play;
  static const crown = PhosphorIconsFill.crown;
  static const downloaded = PhosphorIconsFill.checkCircle;
}

/// Duotone. Feature headers, empty states, anything 28px and up.
/// Render with [PhosphorIcon], not [Icon].
class AppIconsDuo {
  AppIconsDuo._();

  static const exam = PhosphorIconsDuotone.exam;
  static const practice = PhosphorIconsDuotone.bookOpenText;
  static const progress = PhosphorIconsDuotone.chartLineUp;
  static const leaderboard = PhosphorIconsDuotone.ranking;
  static const trophy = PhosphorIconsDuotone.trophy;
  static const streak = PhosphorIconsDuotone.fire;
  static const accuracy = PhosphorIconsDuotone.target;
  static const speed = PhosphorIconsDuotone.gauge;
  static const timer = PhosphorIconsDuotone.timer;
  static const history = PhosphorIconsDuotone.clockCounterClockwise;
  static const email = PhosphorIconsDuotone.envelopeSimple;
  static const offline = PhosphorIconsDuotone.cloudSlash;
  static const download = PhosphorIconsDuotone.downloadSimple;
  static const error = PhosphorIconsDuotone.warningCircle;
  static const launch = PhosphorIconsDuotone.rocketLaunch;
  static const school = PhosphorIconsDuotone.graduationCap;
  static const subjects = PhosphorIconsDuotone.gridFour;
  static const brain = PhosphorIconsDuotone.brain;
  static const compass = PhosphorIconsDuotone.compass;
  static const confetti = PhosphorIconsDuotone.confetti;
  static const notes = PhosphorIconsDuotone.note;
  static const catalog = PhosphorIconsDuotone.bookmarksSimple;
  static const about = PhosphorIconsDuotone.identificationCard;
  static const settings = PhosphorIconsDuotone.slidersHorizontal;
  static const help = PhosphorIconsDuotone.lifebuoy;
  static const signOut = PhosphorIconsDuotone.signOut;
}

/// A duotone icon on a tinted square — the app's one "feature icon" treatment.
///
/// Every place that wanted to make an icon feel important was inventing its own
/// circle, its own tint and its own padding. One widget, so the rhythm of
/// tinted blocks down a screen stays constant.
class AppFeatureIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double? boxSize;
  final BorderRadius? borderRadius;

  const AppFeatureIcon(
    this.icon, {
    super.key,
    required this.color,
    this.size = 24,
    this.boxSize,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final box = boxSize ?? size * 1.85;
    return Container(
      width: box,
      height: box,
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: borderRadius ?? BorderRadius.circular(box * 0.32),
      ),
      alignment: Alignment.center,
      child: PhosphorIcon(icon, size: size, color: color),
    );
  }
}
