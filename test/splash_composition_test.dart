import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/splash/widgets/splash_scene.dart';
import 'package:testflow/shared/widgets/cloud_mascot.dart';

/// Renders the splash scene to `build/splash/`, at the start, mid-bounce and
/// settled, on a small and a large phone. Opt-in; see the other
/// *_composition_test files:
///
///     RENDER_GOLDENS=1 flutter test test/splash_composition_test.dart
final _enabled = Platform.environment['RENDER_GOLDENS'] != null;

void main() {
  setUpAll(() async {
    final loader = FontLoader(AppTypography.brandFamily)
      ..addFont(rootBundle.load('assets/fonts/Satoshi-Variable.ttf'));
    await loader.load();
  });

  for (final (name, size) in [
    ('small', const Size(360, 640)),
    ('large', const Size(393, 852)),
  ]) {
    testWidgets('splash scene on a $name phone', (tester) async {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);

      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(key: key, child: const SplashScene()),
        ),
      );
      await tester.runAsync(() async {
        final context = key.currentContext!;
        await precacheImage(const AssetImage(SplashScene.skyAsset), context);
        await precacheImage(AssetImage(CloudPose.wave.asset), context);
      });

      Directory('build/splash').createSync(recursive: true);
      for (final (label, at) in [
        ('1-mid', const Duration(milliseconds: 450)),
        ('2-settled', const Duration(milliseconds: 1100)),
      ]) {
        await tester.pump(at);
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('build/splash/$name-$label.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
    }, skip: !_enabled);
  }
}
