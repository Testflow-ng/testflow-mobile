import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/cloud_mascot.dart';

/// What the splash looks like: sky, the waving cloud popping in, the name.
/// Holds no app logic, so it can be rendered on its own.
class SplashScene extends StatefulWidget {
  const SplashScene({super.key, this.showLoading = false});

  static const skyAsset = 'assets/images/backgrounds/sky.webp';

  final bool showLoading;

  @override
  State<SplashScene> createState() => _SplashSceneState();
}

class _SplashSceneState extends State<SplashScene>
    with TickerProviderStateMixin {
  late final _intro = AnimationController(
    duration: const Duration(milliseconds: 1100),
    vsync: this,
  );
  late final _float = AnimationController(
    duration: const Duration(milliseconds: 3000),
    vsync: this,
  );
  late final _drift = AnimationController(
    duration: const Duration(seconds: 30),
    vsync: this,
  );

  late final _skyIn = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0, 0.3, curve: Curves.easeOut),
  );
  late final _mascotIn = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.15, 0.8, curve: Curves.easeOutBack),
  );
  late final _squash = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.85, end: 1.08), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1.08, end: 0.96), weight: 30),
    TweenSequenceItem(tween: Tween(begin: 0.96, end: 1.0), weight: 30),
  ]).animate(
    CurvedAnimation(parent: _intro, curve: const Interval(0.15, 0.9)),
  );
  late final _textIn = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.55, 1, curve: Curves.easeOutCubic),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
      _float.stop();
      _drift.stop();
      return;
    }
    if (_intro.isDismissed) _intro.forward();
    if (!_float.isAnimating) _float.repeat();
    if (!_drift.isAnimating) _drift.repeat();
  }

  @override
  void dispose() {
    _intro.dispose();
    _float.dispose();
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mascotWidth =
        (MediaQuery.sizeOf(context).width * 0.55).clamp(190.0, 320.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _SplashColors.skyTop,
        body: Stack(
          fit: StackFit.expand,
          children: [
            FadeTransition(opacity: _skyIn, child: _DriftingSky(drift: _drift)),
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 5),
                  _PoppingIn(
                    appear: _mascotIn,
                    squash: _squash,
                    child: CloudMascot(
                      pose: CloudPose.wave,
                      float: _float,
                      width: mascotWidth,
                    ),
                  ),
                  const Spacer(flex: 3),
                  FadeTransition(
                    opacity: _textIn,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(_textIn),
                      child: const _Title(),
                    ),
                  ),
                  SizedBox(
                    height: 56,
                    child: AnimatedOpacity(
                      opacity: widget.showLoading ? 1 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: _LoadingDots(animation: _float),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DriftingSky extends StatelessWidget {
  const _DriftingSky({required this.drift});

  final Animation<double> drift;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: drift,
      builder: (context, child) => Transform.translate(
        offset: Offset(math.sin(drift.value * 2 * math.pi) * 14, 0),
        child: Transform.scale(scale: 1.08, child: child),
      ),
      child: Image.asset(
        SplashScene.skyAsset,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// Rises from below and lands with a small jelly squash.
class _PoppingIn extends StatelessWidget {
  const _PoppingIn({
    required this.appear,
    required this.squash,
    required this.child,
  });

  final Animation<double> appear;
  final Animation<double> squash;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([appear, squash]),
      builder: (context, child) {
        final t = appear.value;
        final squashY = squash.value;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 80),
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.diagonal3Values(2 - squashY, squashY, 1),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'TestFlow',
              maxLines: 1,
              style: AppTypography.brand(
                fontSize: 40,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.2,
                height: 1.05,
                color: _SplashColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Practise for your next exam.',
            textAlign: TextAlign.center,
            style: AppTypography.brand(
              fontSize: 16,
              height: 1.35,
              color: _SplashColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingDots extends StatelessWidget {
  const _LoadingDots({required this.animation});

  final Animation<double> animation;

  double _opacity(int i) {
    final phase = (animation.value * 3 - i / 3) * 2 * math.pi;
    return 0.35 + 0.65 * (0.5 + 0.5 * math.sin(phase));
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 3; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Opacity(
                  opacity: _opacity(i),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: _SplashColors.inkSoft,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(dimension: 8),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SplashColors {
  _SplashColors._();

  static const skyTop = Color(0xFF47A8FE);
  static const ink = Color(0xFF0A1A38);
  static const inkSoft = Color(0xFF2C4066);
}
