import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/shared/widgets/dropdown_pill.dart';

Widget _app(ValueChanged<String> onPick) => MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Pastels.page,
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Align(
            alignment: Alignment.topCenter,
            child: DropdownPill(
              semanticLabel: 'Choose a level',
              selected: '',
              onSelected: onPick,
              options: const [
                DropdownOption('', 'All levels'),
                DropdownOption('post-utme', 'Post-UTME'),
                DropdownOption('100', '100 level'),
              ],
            ),
          ),
        ),
      ),
    );

double _turns(WidgetTester t) =>
    t.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns;

void main() {
  testWidgets('arrow turns up while open and back after a pick', (t) async {
    String? picked;
    await t.pumpWidget(_app((v) => picked = v));
    expect(_turns(t), 0);
    await t.tap(find.text('All levels'));
    await t.pumpAndSettle();
    expect(_turns(t), 0.5);
    await t.tap(find.text('Post-UTME'));
    await t.pumpAndSettle();
    expect(picked, 'post-utme');
    expect(_turns(t), 0);
  });

  testWidgets('arrow turns back when the menu is dismissed', (t) async {
    await t.pumpWidget(_app((_) {}));
    await t.tap(find.text('All levels'));
    await t.pumpAndSettle();
    await t.tapAt(const Offset(5, 500));
    await t.pumpAndSettle();
    expect(_turns(t), 0);
  });

  testWidgets('render the open menu', (t) async {
    final loader = FontLoader(AppTypography.brandFamily)
      ..addFont(rootBundle.load('assets/fonts/Satoshi-Variable.ttf'));
    await loader.load();
    t.view.physicalSize = const Size(393, 400) * 2;
    t.view.devicePixelRatio = 2;
    final key = GlobalKey();
    await t.pumpWidget(RepaintBoundary(key: key, child: _app((_) {})));
    await t.tap(find.text('All levels'));
    await t.pumpAndSettle();
    await t.runAsync(() async {
      final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final img = await b.toImage(pixelRatio: 2);
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/dropdown').createSync(recursive: true);
      File('build/dropdown/open.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
    t.view.reset();
  }, skip: Platform.environment['RENDER_GOLDENS'] == null);
}
