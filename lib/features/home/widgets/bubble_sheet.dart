import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// The practice record, drawn as shaded OMR bubbles.
///
/// ## Why bubbles
///
/// Every student this app is for has shaded thousands of these with an HB
/// pencil. It is the most recognisable mark in Nigerian exam culture, and
/// using it makes the app's one piece of data visualisation feel like it comes
/// from the same world as the exam — rather than from a dashboard.
///
/// It is also the app's *single* data mark: the streak grid here, the accuracy
/// meters on the subject rows and the progress dots on the resume card are all
/// the same shape at different shading levels. One vocabulary instead of four
/// component styles.
///
/// ## Shading carries meaning geometrically, not just by opacity
///
/// Each step changes the *drawing*, not only the alpha: a ring, a ring with a
/// dot, a concentric fill, a solid, a solid with a halo. Someone who cannot
/// separate two blues at 40% and 60% can still count the steps, and the grid
/// survives being printed or screenshotted through a lossy chat app.
///
/// ## One painter
///
/// 119 bubbles is 119 widgets if you build it the obvious way, and that is a
/// layout pass the phones this ships to cannot spare. This is one
/// [CustomPainter] inside a [RepaintBoundary]; the reveal animation drives a
/// single double rather than rebuilding anything.
class BubbleSheet extends StatelessWidget {
  /// Questions answered per calendar day.
  final Map<DateTime, int> questionsByDay;

  /// 0..1 reveal. 1 paints the finished grid.
  final double reveal;

  /// Rings today in amber when the day is still unshaded — the one place in
  /// the app amber is allowed to mean "expiring".
  final bool highlightToday;

  const BubbleSheet({
    super.key,
    required this.questionsByDay,
    this.reveal = 1,
    this.highlightToday = true,
  });

  static const rows = 7;
  static const diameter = 13.0;
  static const gap = 4.5;
  static const pitch = diameter + gap;

  /// The local store keeps 120 days, so more columns than 17 would draw
  /// guaranteed-empty weeks and make the record look worse than it is.
  static const maxColumns = 17;
  static const minColumns = 8;

  static DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  /// How many weeks fit in [width]. Computed, never hardcoded: at 320pt the
  /// arithmetic that works at 393 overruns the padding.
  static int columnsFor(double width) =>
      ((width + gap) / pitch).floor().clamp(minColumns, maxColumns);

  /// 0 = nothing, then four shading steps. Absolute thresholds, so a heavy day
  /// looks heavy regardless of what the rest of the record looks like.
  static int levelFor(int questions) {
    if (questions <= 0) return 0;
    if (questions < 10) return 1;
    if (questions < 25) return 2;
    if (questions < 50) return 3;
    return 4;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = columnsFor(constraints.maxWidth);

        return RepaintBoundary(
          child: CustomPaint(
            size: Size(
              columns * pitch - gap,
              rows * pitch - gap,
            ),
            painter: _BubbleSheetPainter(
              questionsByDay: questionsByDay,
              columns: columns,
              reveal: reveal,
              highlightToday: highlightToday,
              ink: theme.colorScheme.primary,
              // Passed at full strength with its alpha applied in the painter.
              // withOpacity replaces alpha rather than multiplying it, so
              // pre-tinting here and re-applying there drove empty bubbles to
              // full opacity and painted the grid as a wall of black rings.
              empty: theme.colorScheme.onSurface,
              emptyAlpha: theme.brightness == Brightness.dark ? 0.16 : 0.18,
              atRisk: AppColors.warning,
            ),
          ),
        );
      },
    );
  }
}

class _BubbleSheetPainter extends CustomPainter {
  final Map<DateTime, int> questionsByDay;
  final int columns;
  final double reveal;
  final bool highlightToday;
  final Color ink;
  final Color empty;
  final double emptyAlpha;
  final Color atRisk;

  _BubbleSheetPainter({
    required this.questionsByDay,
    required this.columns,
    required this.reveal,
    required this.highlightToday,
    required this.ink,
    required this.empty,
    required this.emptyAlpha,
    required this.atRisk,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final today = BubbleSheet.dayOf(DateTime.now());
    // The grid ends on today's column, so "now" is always the rightmost mark.
    final lastColumnStart = today.subtract(Duration(days: today.weekday % 7));
    final gridStart =
        lastColumnStart.subtract(Duration(days: (columns - 1) * 7));

    const r = BubbleSheet.diameter / 2;

    for (var col = 0; col < columns; col++) {
      // Columns reveal left to right, each taking a slice of the progress.
      final columnProgress = ((reveal * columns) - col).clamp(0.0, 1.0);
      if (columnProgress <= 0) continue;

      for (var row = 0; row < BubbleSheet.rows; row++) {
        final day = gridStart.add(Duration(days: col * 7 + row));
        if (day.isAfter(today)) continue;

        final centre = Offset(
          col * BubbleSheet.pitch + r,
          row * BubbleSheet.pitch + r,
        );
        final questions = questionsByDay[day] ?? 0;
        final level = BubbleSheet.levelFor(questions);
        final isToday = day == today;

        canvas.save();
        // Scale from 0.92 as it appears, which reads as being pressed onto the
        // page rather than fading in.
        final scale = 0.92 + 0.08 * columnProgress;
        canvas.translate(centre.dx, centre.dy);
        canvas.scale(scale);
        canvas.translate(-centre.dx, -centre.dy);

        _paintBubble(
          canvas,
          centre,
          r,
          level,
          columnProgress,
          isToday: isToday,
          unshadedToday: isToday && level == 0,
        );
        canvas.restore();
      }
    }
  }

  void _paintBubble(
    Canvas canvas,
    Offset centre,
    double r,
    int level,
    double opacity, {
    required bool isToday,
    required bool unshadedToday,
  }) {
    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    switch (level) {
      case 0:
        final live = unshadedToday && highlightToday;
        stroke.color = live
            ? atRisk.withOpacity(0.95 * opacity)
            : empty.withOpacity(emptyAlpha * opacity);
        if (live) stroke.strokeWidth = 1.6;
        canvas.drawCircle(centre, r - 0.6, stroke);
      case 1:
        stroke.color = ink.withOpacity(0.40 * opacity);
        canvas.drawCircle(centre, r - 0.6, stroke);
        fill.color = ink.withOpacity(0.55 * opacity);
        canvas.drawCircle(centre, 2, fill);
      case 2:
        stroke.color = ink.withOpacity(0.55 * opacity);
        canvas.drawCircle(centre, r - 0.6, stroke);
        fill.color = ink.withOpacity(0.60 * opacity);
        canvas.drawCircle(centre, r * 0.58, fill);
      case 3:
        fill.color = ink.withOpacity(opacity);
        canvas.drawCircle(centre, r, fill);
      default:
        fill.color = ink.withOpacity(opacity);
        canvas.drawCircle(centre, r, fill);
        stroke
          ..color = ink.withOpacity(0.35 * opacity)
          ..strokeWidth = 1.5;
        canvas.drawCircle(centre, r + 2.2, stroke);
    }

    // Today always gets a ring, so "now" is findable in the grid even when the
    // day is already shaded.
    if (isToday && !unshadedToday) {
      canvas.drawCircle(
        centre,
        r + 2.6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = ink.withOpacity(0.55 * opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_BubbleSheetPainter old) =>
      old.reveal != reveal ||
      old.columns != columns ||
      old.ink != ink ||
      old.empty != empty ||
      old.emptyAlpha != emptyAlpha ||
      old.highlightToday != highlightToday ||
      !_sameCounts(old.questionsByDay, questionsByDay);

  static bool _sameCounts(Map<DateTime, int> a, Map<DateTime, int> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }
}
