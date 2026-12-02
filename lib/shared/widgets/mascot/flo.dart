import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/theme.dart';
import 'flo_painter.dart';
import 'flo_rig.dart';
import 'flo_state.dart';

export 'flo_state.dart' show FloState;

/// Flo — the TestFlow mascot: an exam script that got up and walked.
///
/// ## The one component
///
/// Every appearance of the mascot in the app goes through this widget or
/// through [FloMessage], which wraps it. There is no second implementation and
/// no per-screen mascot art. A screen names a [FloState] — what the app is
/// telling the student — and the pose and the motion follow from
/// [floBehaviours]. That is what keeps Flo the same character everywhere
/// instead of a family of lookalikes.
///
/// ## Motion
///
/// Driven by [FloRig] on a [Ticker]: springs rather than curves, scheduled
/// blinks and glances rather than a loop, and a face that lags the body. See
/// that file for why none of it is a `sin(t)`.
///
/// ## Cost
///
/// One ticker, one repaint per frame, no rebuilds — the painter listens to a
/// [ValueNotifier] instead of the widget calling `setState`. The ticker is
/// muted automatically when the route is not on top ([TickerMode]), stops
/// entirely under reduced motion or [FloState.idle] at small sizes, and is
/// never running while the widget is disposed.
///
/// ## Accessibility
///
/// Decoration by default and hidden from screen readers: wherever Flo appears,
/// the state is also in the text beside it. Pass [label] only where the mascot
/// carries something the screen does not say in words.
class Flo extends StatefulWidget {
  /// What the app is saying. Everything else follows from this.
  final FloState state;

  /// Width in logical pixels. Height is 1.16x this — Flo is taller than wide.
  final double size;

  /// The ink. Defaults to the theme's primary.
  final Color? color;

  /// What Flo is standing on, for the catchlights and the fold's underside.
  /// Defaults to the scaffold background.
  final Color? surface;

  /// Let the student poke the mascot. Flo hops and looks up. Off by default —
  /// a tappable thing that does nothing but wiggle is a tax on discovery.
  final bool interactive;

  final String? label;

  const Flo({
    super.key,
    this.state = FloState.idle,
    this.size = 96,
    this.color,
    this.surface,
    this.interactive = false,
    this.label,
  });

  @override
  State<Flo> createState() => _FloState();
}

class _FloState extends State<Flo> with SingleTickerProviderStateMixin {
  late final FloRig _rig;
  late final Ticker _ticker;
  final ValueNotifier<FloFrame> _frame = ValueNotifier(FloFrame.still);

  Duration _last = Duration.zero;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _rig = FloRig(
      motion: _motionFor(widget.state),
      // Seeded from the object's identity so two Flos on one screen do not
      // blink in unison, which is the single most robotic thing a pair of
      // mascots can do.
      seed: identityHashCode(this),
    );
    _ticker = createTicker(_tick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _syncTicker();
  }

  @override
  void didUpdateWidget(Flo old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) {
      _rig.setMotion(_motionFor(widget.state));
      _syncTicker();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  FloMotion _motionFor(FloState state) {
    if (_reduceMotion) return FloMotion.still;
    // Below ~44px the body is 40px tall and a 1-unit breath is a third of a
    // pixel: motion there is cost with no visible return.
    if (widget.size < 44) return FloMotion.still;
    return floBehaviours[state]!.motion;
  }

  void _syncTicker() {
    final wants = _motionFor(widget.state) != FloMotion.still;
    _rig.setMotion(_motionFor(widget.state));
    if (wants && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!wants && _ticker.isActive) {
      _ticker.stop();
      _frame.value = FloFrame.still;
    }
  }

  void _tick(Duration elapsed) {
    final dt = _last == Duration.zero
        ? 1 / 60
        : (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _frame.value = _rig.update(dt);
  }

  void _onTap() {
    HapticFeedback.lightImpact();
    _rig.react();
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = FloPalette.from(
      ink: widget.color ?? theme.colorScheme.primary,
      surface: widget.surface ?? theme.scaffoldBackgroundColor,
    );
    final pose = floBehaviours[widget.state]!.pose;
    final size = Size(
      widget.size,
      widget.size * FloPainter.gridHeight / FloPainter.gridWidth,
    );

    Widget mascot = SizedBox(
      width: size.width,
      height: size.height,
      child: ValueListenableBuilder<FloFrame>(
        valueListenable: _frame,
        builder: (context, frame, _) => CustomPaint(
          size: size,
          isComplex: true,
          painter: FloPainter(
            pose: pose,
            frame: frame,
            palette: palette,
            showDetail: widget.size >= 56,
          ),
        ),
      ),
    );

    if (widget.interactive) {
      mascot = GestureDetector(
        onTap: _onTap,
        behavior: HitTestBehavior.opaque,
        child: mascot,
      );
    }

    return widget.label == null
        ? ExcludeSemantics(child: mascot)
        : Semantics(label: widget.label, image: true, child: mascot);
  }
}

/// Flo with a headline, a line of copy and an optional action — the app's one
/// empty / error / success block.
///
/// Composition, not decoration: the mascot is sized against the type rather
/// than dropped in at whatever looked right on the screen it was built for.
/// [size] defaults to 108, which puts Flo's head at roughly the cap height of
/// two lines of the headline above it, and the spacing below is tighter than
/// the spacing above so the mascot reads as belonging to the message rather
/// than floating over it.
class FloMessage extends StatelessWidget {
  final FloState state;
  final String title;
  final String? body;
  final Widget? action;
  final double size;
  final Color? color;

  /// Poke-able. Worth it on a dead end the student may sit on for a while —
  /// an empty history, a 404 — and not worth it mid-task.
  final bool interactive;

  const FloMessage({
    super.key,
    required this.state,
    required this.title,
    this.body,
    this.action,
    this.size = 108,
    this.color,
    this.interactive = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.brightness == Brightness.dark
        ? AppColors.textMutedDark
        : AppColors.textMutedLight;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.screenPadding,
        vertical: AppDimens.space6,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flo(
            state: state,
            size: size,
            color: color,
            interactive: interactive,
          ),
          const SizedBox(height: AppDimens.space4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          if (body != null) ...[
            const SizedBox(height: AppDimens.space2),
            // ~320px is two comfortable lines at this size. Wider and the eye
            // loses the start of the next line on the way back.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                body!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: AppDimens.space5),
            action!,
          ],
        ],
      ),
    );
  }
}
