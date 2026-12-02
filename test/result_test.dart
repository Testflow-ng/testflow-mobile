import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/models/exam.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/exam/result_screen.dart';
import 'package:testflow/features/exam/widgets/result_parts.dart';
import 'package:testflow/shared/widgets/cloud_mascot.dart';

ResultQuestion _q(int i, int? picked, {String? why}) => ResultQuestion(
      index: i,
      stem: 'What is ${i + 2} × 3?',
      options: ['${(i + 2) * 3}', '${i + 5}', '${i * 2}', '0'],
      selectedOption: picked,
      correctOption: 0,
      explanation: why,
      isCorrect: picked == 0,
    );

ExamResult _result(int score) => ExamResult(
      id: 'r1',
      subjectCode: 'MTH102',
      score: score,
      correctCount: 3,
      totalQuestions: 5,
      durationMinutes: 10,
      questions: [
        _q(0, 0, why: 'Multiply the two numbers: 2 × 3 = 6.'),
        _q(1, 2),
        _q(2, null),
        _q(3, 0),
        _q(4, 0),
      ],
    );

Widget _view(
        {ExamResult? result,
        bool failed = false,
        bool waiting = false,
        VoidCallback? onHome}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ResultView(
        result: result,
        failed: failed,
        onRetry: () {},
        onHome: onHome ?? () {},
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  test('outcome of each question', () {
    expect(outcomeOf(_q(0, 0)), Outcome.correct);
    expect(outcomeOf(_q(0, 1)), Outcome.wrong);
    expect(outcomeOf(_q(0, null)), Outcome.skipped);
  });

  for (final (w, h) in [(360.0, 640.0), (393.0, 852.0)]) {
    testWidgets('result shows score, counts and review at ${w.toInt()}', (
      tester,
    ) async {
      tester.view.physicalSize = Size(w, h) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      var home = 0;
      await tester.pumpWidget(
        _view(result: _result(60), onHome: () => home++),
      );
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('60%'), findsOneWidget);
      expect(find.text('Good effort'), findsOneWidget);
      expect(find.text('3 of 5 correct'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      expect(home, 1);

      await tester.scrollUntilVisible(find.text('Review answers'), 200);
      await tester.tap(find.text('Wrong').last);
      await _settle(tester);
      expect(find.text('Question 2'), findsOneWidget);
      expect(find.text('Question 1'), findsNothing);
      await tester.tap(find.text('Skipped').last);
      await _settle(tester);
      expect(find.text('Question 3'), findsOneWidget);
      await tester.tap(find.text('All'));
      await _settle(tester);
      await tester.scrollUntilVisible(find.text('Why'), 200);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('cheer follows the score', (tester) async {
    await tester.pumpWidget(_view(result: _result(85)));
    await _settle(tester);
    expect(find.text('Great work!'), findsOneWidget);
    await tester.pumpWidget(_view(result: _result(30)));
    await _settle(tester);
    expect(find.text('Keep practising'), findsOneWidget);
  });

  testWidgets('failure offers a retry', (tester) async {
    await tester.pumpWidget(_view(failed: true));
    await _settle(tester);
    expect(find.text("Can't load your result."), findsOneWidget);
  });

  testWidgets('render result to build/result/', (tester) async {
    final loader = FontLoader(AppTypography.brandFamily)
      ..addFont(rootBundle.load('assets/fonts/Satoshi-Variable.ttf'));
    await loader.load();
    for (final (name, widget, w, h) in [
      ('result-393', _view(result: _result(60)), 393.0, 2200.0),
      ('result-high', _view(result: _result(90)), 393.0, 852.0),
      ('result-low', _view(result: _result(30)), 360.0, 640.0),
      ('result-loading', _view(), 393.0, 852.0),
    ]) {
      tester.view.physicalSize = Size(w, h) * 2;
      tester.view.devicePixelRatio = 2;
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: key, child: widget));
      await tester.runAsync(() async {
        for (final a in [
          CloudPose.celebrate.asset,
          CloudPose.think.asset,
          CloudPose.sad.asset
        ]) {
          await precacheImage(AssetImage(a), key.currentContext!);
        }
      });
      await _settle(tester);
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/result').createSync(recursive: true);
        File('build/result/$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
    tester.view.reset();
  }, skip: Platform.environment['RENDER_GOLDENS'] == null);
}
