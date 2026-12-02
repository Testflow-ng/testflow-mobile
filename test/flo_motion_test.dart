import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/shared/widgets/mascot/flo_painter.dart';
import 'package:testflow/shared/widgets/mascot/flo_rig.dart';
import 'package:testflow/shared/widgets/mascot/flo_state.dart';

/// The rig has no visual test in the widget tree, so it gets one here: run it
/// at a fixed step and both assert the numbers stay sane and lay the frames out
/// as a filmstrip in `build/flo/` to be looked at.
void main() {
  test('the rig stays within its bounds and never stalls', () {
    for (final motion in FloMotion.values) {
      final rig = FloRig(motion: motion, seed: 3);
      var moved = false;
      var last = FloFrame.still;
      for (var i = 0; i < 60 * 12; i++) {
        final f = rig.update(1 / 60);
        expect(f.bodyY, inInclusiveRange(-40, 20), reason: '$motion bodyY');
        expect(f.stretch, inInclusiveRange(0.85, 1.15), reason: '$motion stretch');
        expect(f.tilt.abs(), lessThan(0.4), reason: '$motion tilt');
        expect(f.blink, inInclusiveRange(0, 1), reason: '$motion blink');
        if (f != last) moved = true;
        last = f;
      }
      if (motion != FloMotion.still) {
        expect(moved, isTrue, reason: '$motion produced no movement at all');
      }
    }
  });

  test('a blink both closes and reopens', () {
    final rig = FloRig(motion: FloMotion.idle, seed: 11);
    var peak = 0.0;
    var closedFrames = 0;
    for (var i = 0; i < 60 * 20; i++) {
      final b = rig.update(1 / 60).blink;
      peak = b > peak ? b : peak;
      if (b > 0.5) closedFrames++;
    }
    expect(peak, greaterThan(0.9), reason: 'the eyes never fully shut');
    // 20s at ~3.5s between blinks, ~6 frames closed each: a lid, not a stare.
    expect(closedFrames, inInclusiveRange(6, 120));
  });

  test('renders filmstrips', () async {
    for (final motion in const [
      FloMotion.hop,
      FloMotion.wave,
      FloMotion.cheer,
      FloMotion.shake,
    ]) {
      await _filmstrip(motion);
    }
  });
}

Future<void> _filmstrip(FloMotion motion) async {
  const frames = 10;
  const step = 4; // sample every 4th frame: ~15fps of a 60fps run
  const cell = 120.0;
  final height = cell * FloPainter.gridHeight / FloPainter.gridWidth;

  final state = floBehaviours.entries
      .firstWhere((e) => e.value.motion == motion)
      .key;
  final rig = FloRig(motion: motion, seed: 5);

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, cell * frames, height),
    Paint()..color = AppColors.backgroundLight,
  );

  final palette = FloPalette.from(
    ink: AppColors.primary,
    surface: AppColors.backgroundLight,
  );

  // Let the entry beat land before sampling.
  for (var i = 0; i < 12; i++) {
    rig.update(1 / 60);
  }

  for (var i = 0; i < frames; i++) {
    late FloFrame frame;
    for (var j = 0; j < step; j++) {
      frame = rig.update(1 / 60);
    }
    canvas.save();
    canvas.translate(i * cell + 10, 0);
    FloPainter(
      pose: floBehaviours[state]!.pose,
      frame: frame,
      palette: palette,
    ).paint(canvas, const Size(100, 116));
    canvas.restore();
  }

  final img = await recorder
      .endRecording()
      .toImage((cell * frames).round(), height.round());
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  Directory('build/flo').createSync(recursive: true);
  File('build/flo/strip_${motion.name}.png')
      .writeAsBytesSync(bytes!.buffer.asUint8List());
}
