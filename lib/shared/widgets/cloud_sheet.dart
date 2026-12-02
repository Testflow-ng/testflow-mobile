import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/theme.dart';
import '../../features/splash/widgets/splash_scene.dart';
import 'cloud_mascot.dart';
import 'one_line_text.dart';

const _ink = Color(0xFF14161C);
const _muted = Color(0xFF6B7385);

/// A full page of cloud sky with a [CloudSheet] slid up from the bottom.
/// Used for setup steps the student must finish (RULE.md MOBILE-8): the page
/// can't be popped.
class CloudSkyPage extends StatelessWidget {
  const CloudSkyPage({super.key, required this.sheet});

  final Widget sheet;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          statusBarBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: const Color(0xFF47A8FE),
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  SplashScene.skyAsset,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  excludeFromSemantics: true,
                ),
              ),
              // A light dim, like Lumo's pop-up, so the sheet's edge reads.
              const Positioned.fill(
                child: ColoredBox(color: Color(0x33061633)),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: SingleChildScrollView(
                  reverse: true,
                  child: _SlideUp(child: sheet),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideUp extends StatefulWidget {
  const _SlideUp({required this.child});

  final Widget child;

  @override
  State<_SlideUp> createState() => _SlideUpState();
}

class _SlideUpState extends State<_SlideUp>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    duration: const Duration(milliseconds: 420),
    vsync: this,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      ),
      child: widget.child,
    );
  }
}

/// Lumo's pop-up as a bottom sheet: a sky strip with the floating cloud, a
/// title and a short line, then [child].
///
/// [step]/[steps] show the setup dots. [handle] draws a drag handle, for sheets
/// that can be dragged away (optional steps only).
class CloudSheet extends StatefulWidget {
  const CloudSheet({
    super.key,
    required this.title,
    required this.lead,
    required this.child,
    this.pose = CloudPose.wave,
    this.step,
    this.steps,
    this.handle = false,
  });

  final String title;
  final String lead;
  final Widget child;
  final CloudPose pose;
  final int? step;
  final int? steps;
  final bool handle;

  @override
  State<CloudSheet> createState() => _CloudSheetState();
}

class _CloudSheetState extends State<CloudSheet>
    with SingleTickerProviderStateMixin {
  late final _float = AnimationController(
    duration: const Duration(milliseconds: 3000),
    vsync: this,
  );

  static const _radius = 28.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _float.stop();
    } else if (!_float.isAnimating) {
      _float.repeat();
    }
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final screen = MediaQuery.sizeOf(context);
    // Shorter sky and cloud on small phones, so the form keeps its room.
    final skyHeight = (screen.height * 0.2).clamp(118.0, 170.0);
    // The cloud (with its shadow) is about 1.15x as tall as it is wide; this
    // keeps clear sky above its head on every phone.
    final mascot = (skyHeight * 0.6).clamp(72.0, 116.0);
    final step = widget.step;
    final steps = widget.steps;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(_radius)),
      child: ColoredBox(
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Sky(
              height: skyHeight,
              handle: widget.handle,
              dots: step != null && steps != null
                  ? _StepDots(step: step, steps: steps)
                  : null,
              child: CloudMascot(
                pose: widget.pose,
                float: _float,
                width: mascot,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OneLineText(
                    widget.title,
                    alignment: Alignment.center,
                    style: AppTypography.brand(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.9,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.lead,
                    textAlign: TextAlign.center,
                    style: AppTypography.brand(
                      fontSize: 15,
                      height: 1.5,
                      color: _muted,
                    ),
                  ),
                  const SizedBox(height: 22),
                  widget.child,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lumo's sky strip: deep blue at the top, lighter below, fading into the
/// white of the sheet.
class _Sky extends StatelessWidget {
  const _Sky({
    required this.child,
    required this.height,
    required this.handle,
    this.dots,
  });

  final Widget child;
  final double height;
  final bool handle;
  final Widget? dots;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF2F78E6),
                    Color(0xFF5592EC),
                    Color(0xFF9CC3F4),
                  ],
                  stops: [0, 0.55, 1],
                ),
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 46,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00FFFFFF), Colors.white],
                ),
              ),
            ),
          ),
          Positioned(
            top: 20,
            left: 0,
            right: 0,
            child: Center(child: child),
          ),
          if (handle)
            Positioned(
              top: 10,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
          if (dots != null) Positioned(top: 16, right: 18, child: dots!),
        ],
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.step, required this.steps});

  final int step;
  final int steps;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step $step of $steps',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= steps; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(left: 6),
              width: i == step ? 20 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: i == step ? 1 : 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
        ],
      ),
    );
  }
}
