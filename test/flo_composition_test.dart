import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/shared/widgets/widgets.dart';

/// Composition, not the drawing: how Flo sits against the type and the button
/// at real phone widths. Writes to `build/flo/` — look at these when changing
/// [FloMessage]'s spacing or size.
///
/// The fonts are bundled, so this renders in the app's real faces.
/// Opt-in. These capture PNGs through `RepaintBoundary.toImage`, which leaves
/// the test isolate hanging at teardown on some machines and turned a
/// one-second suite into a ten-minute timeout. They are a design aid, not a
/// regression test — nothing here asserts. Run them deliberately:
///
///     RENDER_GOLDENS=1 flutter test test/<file>
final _enabled = Platform.environment['RENDER_GOLDENS'] != null;

void main() {
  testWidgets('FloMessage at phone widths', (tester) async {
    for (final size in const [Size(320, 568), Size(393, 852)]) {
      await _capture(
        tester,
        'compose_empty_${size.width.toInt()}.png',
        size,
        FloMessage(
          state: FloState.sleeping,
          title: 'No exams yet',
          body: 'Your completed exams will show up here. Start one from Home.',
          action: AppButton(label: 'Browse subjects', onPressed: () {}),
        ),
      );
    }
  }, skip: !_enabled);

  testWidgets('the error block', (tester) async {
    await _capture(
      tester,
      'compose_error.png',
      const Size(393, 852),
      const ErrorView(message: 'Could not reach the server.'),
    );
  }, skip: !_enabled);
}

Future<void> _capture(
  WidgetTester tester,
  String name,
  Size size,
  Widget child,
) async {
  // physicalSize is in device pixels: at dpr 2 a 393pt phone is 786px wide.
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
        child: Scaffold(body: SafeArea(child: Center(child: child))),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 16));

  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 2);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  Directory('build/flo').createSync(recursive: true);
  File('build/flo/$name').writeAsBytesSync(bytes!.buffer.asUint8List());

  await tester.pumpWidget(const SizedBox());
}
