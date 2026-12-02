import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// A panel of ruled exam paper: flat colour, a margin rule, writing lines and a
/// turned corner.
///
/// This is the app's one large decorative surface, and it is drawn rather than
/// photographed. Every stock image considered for these places was between 300KB
/// and 2MB, downloaded or bundled, identical on every account, and said nothing
/// a thousand other apps have not said. This costs nothing, works on a cold
/// start with no data, and is the same paper the mascot is made of — so the
/// welcome screen, the profile header and Flo all come from one world.
///
/// Used by the welcome hero and the profile cover. If a third place needs a
/// banner, it uses this too; a second painted panel with slightly different
/// rules would undo the point of having one.
class BookletPanel extends StatelessWidget {
  /// Sits behind the panel's content.
  final Widget? child;

  /// Overrides the panel colour. Defaults to the deep brand blue in light mode
  /// and the raised surface in dark, so the panel is the darkest thing on the
  /// screen either way.
  final Color? color;

  /// Fades the bottom edge into the page, for a panel something overlaps.
  final bool fadeBottom;

  const BookletPanel({
    super.key,
    this.child,
    this.color,
    this.fadeBottom = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = color ??
        (isDark ? AppColors.surfaceStrongDark : AppColors.primaryActive);

    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: BookletPanelPainter(base: base)),
        if (fadeBottom)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.center,
                end: Alignment.bottomCenter,
                colors: [
                  base.withOpacity(0),
                  base.withOpacity(isDark ? 0.35 : 0.22),
                ],
              ),
            ),
          ),
        if (child != null) child!,
      ],
    );
  }
}

/// The drawing itself. Public so a screen that already owns its own [Stack] can
/// paint the panel without nesting another one.
class BookletPanelPainter extends CustomPainter {
  final Color base;

  const BookletPanelPainter({required this.base});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = base);

    final rule = Paint()
      ..color = Colors.white.withOpacity(0.055)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    // Writing lines, on the same rhythm as the ones across Flo's body.
    for (var y = size.height * 0.34; y < size.height; y += 26) {
      canvas.drawLine(
        Offset(size.width * 0.16, y),
        Offset(size.width, y),
        rule,
      );
    }

    // The margin rule, brighter than the writing lines the way a real one is.
    canvas.drawLine(
      Offset(size.width * 0.11, 0),
      Offset(size.width * 0.11, size.height),
      Paint()
        ..color = Colors.white.withOpacity(0.13)
        ..strokeWidth = 2,
    );

    // The turned corner, top right: the one piece of geometry on the panel,
    // and what ties it to the mascot's silhouette.
    final fold = (size.shortestSide * 0.14).clamp(28.0, 64.0);
    canvas.drawPath(
      Path()
        ..moveTo(size.width - fold, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, fold)
        ..close(),
      Paint()..color = Colors.white.withOpacity(0.10),
    );
    canvas.drawLine(
      Offset(size.width - fold, 0),
      Offset(size.width, fold),
      Paint()
        ..color = Colors.white.withOpacity(0.20)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(BookletPanelPainter old) => old.base != base;
}
