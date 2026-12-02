import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/models/exam.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/exam/exam_screen.dart';
import 'package:testflow/features/exam/widgets/exam_parts.dart';
import 'package:testflow/features/exam/widgets/exam_sheets.dart';
import 'package:testflow/shared/widgets/cloud_mascot.dart';

List<ExamQuestion> _questions({int n = 20}) => [
      for (var i = 0; i < n; i++)
        ExamQuestion(
          index: i,
          stem: i == 2
              ? 'A car moves from rest with a constant acceleration of 2 m/s². How far does it travel in 5 seconds?'
              : 'Question number ${i + 1}?',
          options: const ['10 m', '25 m', '50 m', '100 m'],
          selectedOption: i < 6 ? i % 4 : null,
          markedForReview: i == 4,
        ),
    ];

Widget _view({
  List<ExamQuestion>? questions,
  int current = 2,
  int seconds = 754,
  int strikes = 0,
  bool timeUp = false,
  Map<String, int>? taps,
  ValueChanged<int>? onSelect,
}) {
  void hit(String k) => taps?[k] = (taps[k] ?? 0) + 1;
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: ExamView(
      subjectCode: 'PHY102',
      questions: questions ?? _questions(),
      currentIndex: current,
      secondsLeft: seconds,
      textScale: 1,
      busy: false,
      timeUp: timeUp,
      strikes: strikes,
      onSelect: onSelect ?? (_) {},
      onClear: () => hit('clear'),
      onPrevious: () => hit('prev'),
      onNext: () => hit('next'),
      onMark: () => hit('mark'),
      onPalette: () => hit('palette'),
      onCalculator: () => hit('calc'),
      onTextSize: () => hit('text'),
      onRules: () => hit('rules'),
      onSubmit: () => hit('submit'),
    ),
  );
}

Widget _sheet(Widget sheet) => MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF8FB4F0),
        body: Align(
          alignment: Alignment.bottomCenter,
          child: SingleChildScrollView(child: sheet),
        ),
      ),
    );

void _size(WidgetTester tester, double w, double h) {
  tester.view.physicalSize = Size(w, h) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  test('timer formats minutes and hours', () {
    expect(TimerPill.format(754), '12:34');
    expect(TimerPill.format(59), '00:59');
    expect(TimerPill.format(3725), '1:02:05');
  });

  for (final (w, h) in [(360.0, 640.0), (393.0, 852.0)]) {
    testWidgets('exam screen works at ${w.toInt()}', (tester) async {
      _size(tester, w, h);
      final taps = <String, int>{};
      int? picked;
      await tester.pumpWidget(_view(taps: taps, onSelect: (i) => picked = i));
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('PHY102'), findsOneWidget);
      expect(find.text('Question 3 of 20'), findsOneWidget);
      expect(find.text('12:34'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('50 m'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('50 m'));
      expect(picked, 2);
      for (final (tip, key) in [
        ('Mark for review', 'mark'),
        ('All questions', 'palette'),
        ('Calculator', 'calc'),
        ('Text size', 'text'),
        ('Exam rules', 'rules'),
        ('Previous question', 'prev'),
        ('End exam', 'submit'),
      ]) {
        await tester.tap(find.byTooltip(tip));
        expect(taps[key], 1, reason: tip);
      }
      await tester.tap(find.text('Next'));
      expect(taps['next'], 1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the last question shows Submit', (tester) async {
    _size(tester, 393, 852);
    final taps = <String, int>{};
    await tester.pumpWidget(_view(current: 19, taps: taps));
    await _settle(tester);
    await tester.tap(find.text('Submit'));
    expect(taps['submit'], 1);
  });

  testWidgets('strike banner and time up cover', (tester) async {
    _size(tester, 393, 852);
    await tester.pumpWidget(_view(strikes: 2, seconds: 40));
    await _settle(tester);
    expect(
        find.text("You left the app. That's strike 2 of 3."), findsOneWidget);
    await tester.pumpWidget(_view(timeUp: true, seconds: 0));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text("Time's up"), findsOneWidget);
  });

  testWidgets('submit sheet counts and choices', (tester) async {
    _size(tester, 393, 852);
    SubmitChoice? choice;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => choice = await showExamSheet<SubmitChoice>(
                context,
                const SubmitSheet(
                  answered: 14,
                  skipped: 6,
                  marked: 1,
                  secondsLeft: 360,
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await _settle(tester);
    expect(find.text('Submit your exam?'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    expect(find.text('6 minutes left'), findsOneWidget);
    expect(find.text('Skipped questions score zero.'), findsOneWidget);
    await tester.tap(find.text('Go to first skipped'));
    await _settle(tester);
    expect(choice, SubmitChoice.goToSkipped);

    await tester.tap(find.text('open'));
    await _settle(tester);
    await tester.tap(find.text('Submit'));
    await _settle(tester);
    expect(choice, SubmitChoice.submit);
  });

  testWidgets('all answered hides the skipped jump', (tester) async {
    _size(tester, 393, 852);
    await tester.pumpWidget(
      _sheet(
        const SubmitSheet(
          answered: 20,
          skipped: 0,
          marked: 0,
          secondsLeft: 30,
        ),
      ),
    );
    await _settle(tester);
    expect(find.text('Go to first skipped'), findsNothing);
    expect(find.text('Under a minute left'), findsOneWidget);
  });

  testWidgets('palette jumps to a question', (tester) async {
    _size(tester, 393, 852);
    int? jumped;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => jumped = await showExamSheet<int>(
                context,
                PaletteSheet(
                  questions: _questions(n: 60),
                  currentIndex: 2,
                  onSubmit: () {},
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await _settle(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('5'));
    await _settle(tester);
    expect(jumped, 4);
  });

  testWidgets('render exam to build/exam/', (tester) async {
    final loader = FontLoader(AppTypography.brandFamily)
      ..addFont(rootBundle.load('assets/fonts/Satoshi-Variable.ttf'));
    await loader.load();
    for (final (name, widget, w, h) in [
      ('exam-393', _view(), 393.0, 852.0),
      ('exam-360', _view(), 360.0, 640.0),
      ('exam-strike', _view(strikes: 2, seconds: 42, current: 7), 393.0, 852.0),
      (
        'exam-loading',
        const MaterialApp(home: ExamLoadView(failed: false, onRetry: _noop)),
        393.0,
        852.0
      ),
      (
        'submit',
        _sheet(const SubmitSheet(
            answered: 14, skipped: 6, marked: 1, secondsLeft: 360)),
        393.0,
        852.0
      ),
      (
        'palette',
        _sheet(PaletteSheet(
            questions: _questions(n: 40), currentIndex: 2, onSubmit: () {})),
        393.0,
        852.0
      ),
      ('rules', _sheet(const RulesSheet()), 393.0, 900.0),
      ('timeup', _view(timeUp: true, seconds: 0), 393.0, 852.0),
    ]) {
      tester.view.physicalSize = Size(w, h) * 2;
      tester.view.devicePixelRatio = 2;
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: key, child: widget));
      await tester.runAsync(() async {
        for (final a in [
          CloudPose.think.asset,
          CloudPose.celebrate.asset,
          'assets/images/backgrounds/sky.webp',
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
        Directory('build/exam').createSync(recursive: true);
        File('build/exam/$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
    tester.view.reset();
  }, skip: Platform.environment['RENDER_GOLDENS'] == null);
}

void _noop() {}
