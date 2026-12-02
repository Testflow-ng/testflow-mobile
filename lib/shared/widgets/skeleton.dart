import 'package:flutter/material.dart';

/// A soft grey-blue shape with a light sweep across it, standing in for
/// content that is still loading. Rounded like the cards it replaces, so the
/// page doesn't jump when the real thing lands.
class Skeleton extends StatelessWidget {
  const Skeleton({
    super.key,
    this.width,
    required this.height,
    this.radius = 20,
    this.circle = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: circle ? height : width,
      height: height,
      decoration: BoxDecoration(
        color: _base,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

const _base = Color(0xFFE8EDF4);
const _shine = Color(0xFFF6F8FB);

/// Sweeps a highlight across every [Skeleton] under it. One sweep for the
/// whole page, so all the shapes shine together. Still when the phone asks
/// for less motion.
class SkeletonShimmer extends StatefulWidget {
  const SkeletonShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _sweep.stop();
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _sweep,
          child: widget.child,
          builder: (context, child) {
            final t =
                _sweep.value * 3 - 1; // -1 .. 2, off one edge to the other
            return ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (rect) => LinearGradient(
                begin: Alignment(t - 1, -0.3),
                end: Alignment(t, 0.3),
                colors: const [_base, _shine, _base],
                stops: const [0.25, 0.5, 0.75],
              ).createShader(rect),
              child: child,
            );
          },
        ),
      ),
    );
  }
}

/// A column of card-shaped skeletons: the usual stand-in for a list.
class SkeletonCards extends StatelessWidget {
  const SkeletonCards({
    super.key,
    this.count = 4,
    this.height = 84,
    this.radius = 24,
    this.gap = 12,
  });

  final int count;
  final double height;
  final double radius;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: Column(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) SizedBox(height: gap),
            Skeleton(height: height, radius: radius),
          ],
        ],
      ),
    );
  }
}

/// A row skeleton: circle on the left, two lines of text beside it.
class SkeletonRow extends StatelessWidget {
  const SkeletonRow({super.key, this.circle = 52});

  final double circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE6E9F0)),
      ),
      child: Row(
        children: [
          Skeleton(height: circle, circle: true),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.6,
                  child: Skeleton(height: 14, radius: 7),
                ),
                SizedBox(height: 10),
                FractionallySizedBox(
                  widthFactor: 0.4,
                  child: Skeleton(height: 12, radius: 6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A padded, scrollable list of card skeletons, for a whole loading page.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 5, this.tileHeight = 84});

  final int count;
  final double tileHeight;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [SkeletonCards(count: count, height: tileHeight)],
    );
  }
}
