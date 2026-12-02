import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/onboarding/onboarding_pages.dart';
import 'package:testflow/features/onboarding/onboarding_screen.dart';

/// Renders each onboarding page to `build/onboarding/`. Opt-in; see the other
/// *_composition_test files:
///
///     RENDER_GOLDENS=1 flutter test test/onboarding_composition_test.dart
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
    for (var page = 0; page < onboardingPages.length; page++) {
      testWidgets('onboarding page ${page + 1} on a $name phone',
          (tester) async {
        tester.view.physicalSize = size * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);

        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            debugShowCheckedModeBanner: false,
            home: RepaintBoundary(
              key: key,
              child: OnboardingView(onFinish: () {}, initialPage: page),
            ),
          ),
        );
        await tester.runAsync(() async {
          final context = key.currentContext!;
          for (final p in onboardingPages) {
            await precacheImage(AssetImage(p.pose.asset), context);
            await precacheImage(AssetImage(p.object), context);
          }
        });
        await tester.pump(const Duration(milliseconds: 600));

        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          Directory('build/onboarding').createSync(recursive: true);
          File('build/onboarding/$name-page${page + 1}.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }, skip: !_enabled);
    }
  }
}
