import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/exam/widgets/calculator_sheet.dart';

/// The keypad overflowed its sheet by 42px on an iPhone 17 Pro, clipping the
/// bottom row. These pin it on the shortest phone the app supports and on a
/// tall one.
void main() {
  Future<void> pumpAt(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: CalculatorSheet(),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  for (final size in const [
    Size(320, 568), // iPhone SE 1st gen, the floor
    Size(393, 852), // iPhone 17 Pro, where it was reported
    Size(430, 932), // the tallest
  ]) {
    testWidgets('no overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
      await pumpAt(tester, size);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('every key stays tappable at the smallest size', (tester) async {
    await pumpAt(tester, const Size(320, 568));
    // '=' is on the last row: if the sheet clipped, this is what got lost.
    final equals = find.text('=');
    expect(equals, findsOneWidget);
    final box = tester.getRect(equals.first);
    expect(box.height, greaterThan(0));
    await tester.tap(equals);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
