import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/shared/widgets/mascot/flo.dart';

Widget _host(Widget child, {bool reduceMotion = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Theme(data: ThemeData.light(), child: Center(child: child)),
      ),
    );

void main() {
  testWidgets('every state builds and animates without throwing',
      (tester) async {
    for (final state in FloState.values) {
      await tester.pumpWidget(_host(Flo(state: state, size: 96)));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: '$state threw');
    }
    // Leave the tree empty so the pending ticker is disposed with the widget.
    await tester.pumpWidget(_host(const SizedBox()));
  });

  testWidgets('reduced motion leaves no ticker running', (tester) async {
    await tester.pumpWidget(
      _host(const Flo(state: FloState.excited), reduceMotion: true),
    );
    await tester.pump(const Duration(milliseconds: 16));
    // pumpAndSettle only returns if nothing is scheduling frames.
    await tester.pumpAndSettle();
  });

  testWidgets('a tiny Flo does not animate', (tester) async {
    await tester.pumpWidget(_host(const Flo(state: FloState.idle, size: 32)));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pumpAndSettle();
  });

  testWidgets('disposing mid-animation is clean', (tester) async {
    await tester.pumpWidget(_host(const Flo(state: FloState.celebration)));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpWidget(_host(const SizedBox()));
    expect(tester.takeException(), isNull);
  });

  testWidgets('changing state switches motion without a rebuild storm',
      (tester) async {
    await tester.pumpWidget(_host(const Flo(state: FloState.idle)));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(_host(const Flo(state: FloState.success)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(_host(const SizedBox()));
  });

  testWidgets('FloMessage lays out inside a small viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(
        const SizedBox(
          width: 320,
          height: 480,
          child: FloMessage(
            state: FloState.sleeping,
            title: 'No exams yet',
            body: 'Your completed exams will show up here.',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(_host(const SizedBox()));
  });
}
