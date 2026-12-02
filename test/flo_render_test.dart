import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/shared/widgets/mascot/flo_painter.dart';
import 'package:testflow/shared/widgets/mascot/flo_rig.dart';
import 'package:testflow/shared/widgets/mascot/flo_state.dart';

/// Flo is a drawing, and a drawing has to be looked at rather than reasoned
/// about. This renders every state to `build/flo/` at the size the mascot
/// actually appears — open the PNGs after touching [FloPainter] or the
/// behaviour table and check the poses still read.
void main() {
  test('every state has a behaviour', () {
    for (final state in FloState.values) {
      expect(floBehaviours[state], isNotNull, reason: '$state has no behaviour');
    }
  });

  test('renders every state', () async {
    await _sheet('states.png', FloState.values, cell: 170, floWidth: 108);
  });

  test('renders a large idle for judging the drawing', () async {
    await _sheet('zoom.png', const [FloState.idle, FloState.greeting],
        cell: 380, floWidth: 300);
  });

  test('renders the small sizes', () async {
    // The sizes Flo is actually used at, to check the drawing survives them.
    await _sheet('sizes.png', const [FloState.idle], cell: 170, floWidth: 108);
    for (final w in const [40.0, 56.0, 72.0]) {
      await _sheet('size_${w.toInt()}.png', const [FloState.happy],
          cell: w * 1.6, floWidth: w);
    }
  });
}

Future<void> _sheet(
  String name,
  List<FloState> states, {
  required double cell,
  required double floWidth,
}) async {
  final dir = Directory('build/flo')..createSync(recursive: true);
  final cols = states.length < 4 ? states.length : 4;
  final rows = (states.length / cols).ceil();
  final height = cell * FloPainter.gridHeight / FloPainter.gridWidth;

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, cell * cols, height * rows),
    Paint()..color = AppColors.backgroundLight,
  );

  final palette = FloPalette.from(
    ink: AppColors.primary,
    surface: AppColors.backgroundLight,
  );

  for (var i = 0; i < states.length; i++) {
    canvas.save();
    canvas.translate(
      (i % cols) * cell + (cell - floWidth) / 2,
      (i ~/ cols) * height + 12,
    );
    FloPainter(
      pose: floBehaviours[states[i]]!.pose,
      // Mid-loop, so the props (dots, z's, sparkles, the tear) are on screen.
      frame: const FloFrame(propPhase: 0.4),
      palette: palette,
      showDetail: floWidth >= 56,
    ).paint(
      canvas,
      Size(floWidth, floWidth * FloPainter.gridHeight / FloPainter.gridWidth),
    );
    canvas.restore();
  }

  final img = await recorder.endRecording().toImage(
    (cell * cols).round(),
    (height * rows).round(),
  );
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  File('${dir.path}/$name').writeAsBytesSync(bytes!.buffer.asUint8List());
}
