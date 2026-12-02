import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/models/exam.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/history/history_copy.dart';
import 'package:testflow/features/history/history_screen.dart';
import 'package:testflow/features/history/subject_history_screen.dart';
import 'package:testflow/features/history/widgets/history_parts.dart';
import 'package:testflow/shared/widgets/cloud_mascot.dart';
import 'package:testflow/shared/widgets/round_back_button.dart';

final _now = DateTime(2026, 12, 2, 15, 0);

SessionSummary _done(String id, int score, DateTime at,
        {String code = 'MTH102'}) =>
    SessionSummary(
      id: id,
      subjectCode: code,
      status: 'submitted',
      score: score,
      correctCount: (score * 20 / 100).round(),
      totalQuestions: 20,
      startedAt: at,
      submittedAt: at,
    );

SessionSummary _open(String id, {String code = 'MTH102'}) => SessionSummary(
      id: id,
      subjectCode: code,
      status: 'in_progress',
      totalQuestions: 20,
      startedAt: _now,
    );

const _done3 = [
  SubjectDone(code: 'MTH102', attempts: 3, average: 67, best: 85),
  SubjectDone(code: 'CHM102', attempts: 2, average: 43, best: 45),
  SubjectDone(code: 'GST112', attempts: 1, average: 72, best: 72),
];

const _titles = {
  'MTH102': 'Elementary Mathematics II',
  'CHM102': 'Introduction to Organic Chemistry',
  'GST112': 'Use of English',
};

final _mth = [
  _open('o1'),
  _done('local-1', 85, DateTime(2026, 12, 2, 13, 5)),
  _done('s2', 60, DateTime(2026, 12, 1, 18, 40)),
  _done('s3', 55, DateTime(2026, 11, 28, 10, 0)),
  _done('s4', 40, DateTime(2026, 11, 20, 10, 0)),
  _done('s5', 72, DateTime(2026, 11, 18, 9, 0)),
];

Widget _history({
  List<SubjectDone>? subjects = _done3,
  bool failed = false,
  SessionSummary? unfinished,
  ValueChanged<String>? onSubject,
  ValueChanged<SessionSummary>? onContinue,
  VoidCallback? onStart,
  VoidCallback? onRetry,
}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HistoryView(
        subjects: subjects,
        failed: failed,
        examsTaken: 6,
        bestScore: 85,
        titles: _titles,
        unfinished: unfinished,
        onRefresh: () async {},
        onRetry: onRetry ?? () {},
        onSubject: onSubject ?? (_) {},
        onContinue: onContinue ?? (_) {},
        onStart: onStart ?? () {},
      ),
    );

Widget _subject({
  List<SessionSummary>? sessions,
  bool failed = false,
  bool hasMore = false,
  String? title = 'Elementary Mathematics II',
  ValueChanged<SessionSummary>? onOpen,
  ValueChanged<SessionSummary>? onContinue,
  VoidCallback? onBack,
  VoidCallback? onLoadMore,
}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SubjectHistoryView(
        code: 'MTH102',
        title: title,
        sessions: sessions,
        failed: failed,
        hasMore: hasMore,
        now: _now,
        onBack: onBack ?? () {},
        onRefresh: () async {},
        onRetry: () {},
        onLoadMore: onLoadMore ?? () {},
        onOpen: onOpen ?? (_) {},
        onContinue: onContinue ?? (_) {},
        waitingToUpload: (id) => id.startsWith('local-'),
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
  group('HistoryCopy', () {
    test('day: today, yesterday, then weekday and date', () {
      expect(HistoryCopy.day(DateTime(2026, 12, 2, 1), _now), 'Today');
      expect(HistoryCopy.day(DateTime(2026, 12, 1, 23), _now), 'Yesterday');
      expect(HistoryCopy.day(DateTime(2026, 11, 30), _now), 'Mon 30 Nov');
      expect(HistoryCopy.day(DateTime(2025, 11, 30), _now), 'Sun 30 Nov 2025');
    });

    test('time and exam counts', () {
      expect(HistoryCopy.time(DateTime(2026, 1, 1, 9, 5)), '09:05');
      expect(HistoryCopy.examsAverage(1, 70), '1 exam, average 70%');
      expect(HistoryCopy.examsAverage(3, 67), '3 exams, average 67%');
    });
  });

  group('SubjectDone.from', () {
    const stats = [
      SubjectStats(
        subjectCode: 'MTH102',
        attempts: 2,
        averageScore: 50,
        bestScore: 60,
      ),
      SubjectStats(
        subjectCode: 'BIO101',
        attempts: 0,
        averageScore: 0,
        bestScore: 0,
      ),
    ];

    test('keeps only subjects with exams', () {
      final out = SubjectDone.from(stats, const []);
      expect(out.map((s) => s.code), ['MTH102']);
    });

    test('folds in finished exams waiting to upload', () {
      final out = SubjectDone.from(stats, [
        _done('local-a', 80, _now),
        _done('local-b', 90, _now, code: 'PHY102'),
        _open('local-c', code: 'CHM102'),
      ]);
      final mth = out.firstWhere((s) => s.code == 'MTH102');
      expect([mth.attempts, mth.average, mth.best], [3, 60, 80]);
      expect(out.map((s) => s.code), ['MTH102', 'PHY102']);
    });
  });

  test('chart takes the newest ten finished scores, oldest first', () {
    final many = [
      _open('o'),
      for (var i = 0; i < 14; i++)
        _done('x$i', 90 - i, _now.subtract(Duration(hours: i))),
    ];
    final scores = ScoresChart.lastTen(many);
    expect(scores.length, 10);
    expect(scores.last, 90);
    expect(scores.first, 81);
  });

  test('score colours', () {
    expect(scorePastel(70), Pastels.mint);
    expect(scorePastel(50), Pastels.butter);
    expect(scorePastel(49).fill, isNot(Pastels.butter.fill));
  });

  for (final (w, h) in [(360.0, 640.0), (393.0, 852.0)]) {
    testWidgets('History shows only subjects done at ${w.toInt()}', (
      tester,
    ) async {
      _size(tester, w, h);
      String? opened;
      SessionSummary? continued;
      await tester.pumpWidget(
        _history(
          unfinished: _open('o9', code: 'PHY102'),
          onSubject: (c) => opened = c,
          onContinue: (s) => continued = s,
        ),
      );
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Your history'), findsOneWidget);
      expect(find.text('All subjects'), findsNothing);
      expect(find.text('Finish PHY102?'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      expect(continued?.id, 'o9');

      expect(find.text('Exams taken'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);

      final card = find.text('Introduction to Organic Chemistry');
      await tester.scrollUntilVisible(card, 200);
      expect(find.text('2 exams, average 43%'), findsOneWidget);
      await tester.tap(card);
      expect(opened, 'CHM102');

      await tester.scrollUntilVisible(find.text('Use of English'), 200);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a subject page lists its exams at ${w.toInt()}', (
      tester,
    ) async {
      _size(tester, w, h);
      SessionSummary? opened;
      SessionSummary? continued;
      var back = false;
      await tester.pumpWidget(
        _subject(
          sessions: _mth,
          onOpen: (s) => opened = s,
          onContinue: (s) => continued = s,
          onBack: () => back = true,
        ),
      );
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Elementary Mathematics II'), findsOneWidget);
      expect(find.text('Last 10 scores'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      expect(continued?.id, 'o1');
      await tester.tap(find.byType(RoundBackButton));
      expect(back, isTrue);

      final row = find.text('17 of 20 correct');
      await tester.scrollUntilVisible(row, 200);
      expect(find.text('Waiting to upload'), findsOneWidget);
      await tester.tap(row);
      expect(opened?.id, 'local-1');

      await tester.scrollUntilVisible(find.text('Yesterday, 18:40'), 200);
      await tester.scrollUntilVisible(find.text('Wed 18 Nov, 09:00'), 200);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('no exams yet offers to start practising', (tester) async {
    _size(tester, 360, 640);
    var started = false;
    await tester.pumpWidget(
      _history(subjects: const [], onStart: () => started = true),
    );
    await _settle(tester);
    expect(find.text('No exams yet.'), findsOneWidget);
    expect(find.text('Exams taken'), findsNothing);
    await tester.tap(find.text('Start practising'));
    expect(started, isTrue);
  });

  testWidgets('a failed load says so and retries', (tester) async {
    _size(tester, 360, 640);
    var retried = false;
    await tester.pumpWidget(
      _history(subjects: null, failed: true, onRetry: () => retried = true),
    );
    await _settle(tester);
    expect(find.text("Can't load your history."), findsOneWidget);
    expect(find.text('Check your connection.'), findsOneWidget);
    expect(find.byType(CloudMascot), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });

  testWidgets('a subject with no exams says so', (tester) async {
    _size(tester, 360, 640);
    await tester.pumpWidget(_subject(sessions: const []));
    await _settle(tester);
    expect(find.text('No exams for this subject yet.'), findsOneWidget);
  });

  testWidgets('no course name falls back to the code as the title', (
    tester,
  ) async {
    _size(tester, 360, 640);
    await tester.pumpWidget(_subject(sessions: _mth, title: null));
    await _settle(tester);
    expect(find.text('MTH102'), findsOneWidget);
  });

  testWidgets('hundreds of exams scroll and ask for more near the end', (
    tester,
  ) async {
    _size(tester, 360, 640);
    var asked = 0;
    final many = [
      for (var i = 0; i < 300; i++)
        _done('m$i', i % 100, _now.subtract(Duration(hours: i * 5))),
    ];
    await tester.pumpWidget(
      _subject(sessions: many, hasMore: true, onLoadMore: () => asked++),
    );
    await _settle(tester);
    await tester.fling(find.byType(ListView), const Offset(0, -30000), 8000);
    await _settle(tester);
    expect(tester.takeException(), isNull);
    expect(asked, greaterThan(0));
  });

  testWidgets('render history to build/history/', (tester) async {
    final loader = FontLoader(AppTypography.brandFamily)
      ..addFont(rootBundle.load('assets/fonts/Satoshi-Variable.ttf'));
    await loader.load();

    for (final (name, widget, w, h) in [
      (
        'history-393',
        _history(unfinished: _open('o9', code: 'PHY102')),
        393.0,
        1500.0
      ),
      ('history-360', _history(), 360.0, 640.0),
      ('history-empty', _history(subjects: const []), 393.0, 852.0),
      ('history-failed', _history(subjects: null, failed: true), 393.0, 852.0),
      ('subject-393', _subject(sessions: _mth), 393.0, 1100.0),
      ('subject-360', _subject(sessions: _mth), 360.0, 640.0),
    ]) {
      tester.view.physicalSize = Size(w, h) * 2;
      tester.view.devicePixelRatio = 2;
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: key, child: widget));
      await tester.runAsync(() async {
        for (final asset in [
          CloudPose.think.asset,
          CloudPose.sad.asset,
          'assets/images/objects/books.webp',
          'assets/images/objects/trophy.webp',
        ]) {
          await precacheImage(AssetImage(asset), key.currentContext!);
        }
      });
      await _settle(tester);
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/history').createSync(recursive: true);
        File('build/history/$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
    tester.view.reset();
  }, skip: Platform.environment['RENDER_GOLDENS'] == null);
}
