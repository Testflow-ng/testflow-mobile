import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/models/exam.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/achievements/achievements_screen.dart';
import 'package:testflow/features/achievements/widgets/progress_parts.dart';
import 'package:testflow/shared/widgets/cloud_mascot.dart';

final _today = DateTime(2026, 12, 2, 15);

SessionSummary _done(String id, int score, DateTime at, {int total = 20}) =>
    SessionSummary(
      id: id,
      subjectCode: 'MTH102',
      status: 'submitted',
      score: score,
      correctCount: (score * total / 100).round(),
      totalQuestions: total,
      startedAt: at,
      submittedAt: at,
    );

final _sessions = [
  _done('a', 85, DateTime(2026, 12, 2, 9)),
  _done('b', 100, DateTime(2026, 12, 1, 9), total: 50),
  _done('c', 40, DateTime(2026, 11, 30, 9)),
  _done('d', 60, DateTime(2026, 11, 20, 9)),
];

Widget _view({List<SessionSummary>? sessions, bool failed = false}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ProgressView(
        sessions: sessions,
        failed: failed,
        streak: 3,
        today: _today,
        onBack: () {},
        onRefresh: () async {},
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  test('month dots cover five weeks, Monday first, ending this Sunday', () {
    final days = MonthDots.daysFor(_today);
    expect(days.length, 35);
    expect(days.first, DateTime(2026, 11, 2));
    expect(days.last, DateTime(2026, 12, 6));
    expect(days.every((d) => d.hour == 0), isTrue);
  });

  test('active days count only this calendar month', () {
    final byDay = ProgressView.questionsByDay(_sessions);
    expect(MonthDots.activeThisMonth(byDay, _today), 2);
    expect(byDay[DateTime(2026, 12, 1)], 50);
  });

  test('longest run of practice days', () {
    expect(ProgressView.longestRun(_sessions), 3);
    expect(ProgressView.longestRun(const []), 0);
  });

  for (final (w, h) in [(360.0, 640.0), (393.0, 852.0)]) {
    testWidgets('shows level, tiles, month and badges at ${w.toInt()}', (
      tester,
    ) async {
      tester.view.physicalSize = Size(w, h) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_view(sessions: _sessions));
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Your progress'), findsOneWidget);
      expect(find.text('3 day streak'), findsOneWidget);
      expect(find.text('Correct answers'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('2 days this month'), 200);
      await tester.scrollUntilVisible(find.text('Clean sheet'), 200);
      await tester.scrollUntilVisible(find.text('Night owl'), 200);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('loading shows skeletons, failure offers retry', (tester) async {
    await tester.pumpWidget(_view());
    await tester.pump();
    expect(find.text('Level 1'), findsNothing);
    await tester.pumpWidget(_view(failed: true));
    await _settle(tester);
    expect(find.text("Can't load your progress."), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('render progress to build/progress/', (tester) async {
    final loader = FontLoader(AppTypography.brandFamily)
      ..addFont(rootBundle.load('assets/fonts/Satoshi-Variable.ttf'));
    await loader.load();
    for (final (name, widget, w, h) in [
      ('progress-393', _view(sessions: _sessions), 393.0, 1900.0),
      ('progress-360', _view(sessions: _sessions), 360.0, 640.0),
      ('progress-loading', _view(), 393.0, 852.0),
    ]) {
      tester.view.physicalSize = Size(w, h) * 2;
      tester.view.devicePixelRatio = 2;
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: key, child: widget));
      await tester.runAsync(() async {
        for (final a in [
          CloudPose.celebrate.asset,
          CloudPose.sad.asset,
          'assets/images/objects/books.webp',
          'assets/images/objects/trophy.webp',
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
        Directory('build/progress').createSync(recursive: true);
        File('build/progress/$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
    tester.view.reset();
  }, skip: Platform.environment['RENDER_GOLDENS'] == null);
}
