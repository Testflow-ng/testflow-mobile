import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/models/exam.dart';
import 'package:testflow/core/models/subject.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/home/home_screen.dart';
import 'package:testflow/features/home/widgets/week_chart.dart';
import 'package:testflow/features/main/widgets/app_nav_bar.dart';
import 'package:testflow/shared/widgets/app_icon.dart';
import 'package:testflow/shared/widgets/cloud_mascot.dart';

// A Wednesday, so the week chart has days on both sides of "today".
final _today = DateTime(2026, 12, 2, 15);

SessionSummary _done(String code, int daysAgo, int score) => SessionSummary(
      id: '$code-$daysAgo-$score',
      subjectCode: code,
      status: 'submitted',
      score: score,
      correctCount: score ~/ 5,
      totalQuestions: 20,
      submittedAt: _today.subtract(Duration(days: daysAgo)),
    );

final _subjects = [
  for (final (code, title, n) in [
    ('MTH102', 'Elementary Mathematics II', 210),
    ('CHM102', 'Introduction to Organic Chemistry', 123),
    ('PHY102', 'General Physics II', 160),
    ('GST112', 'Use of English', 90),
    ('ECO102', 'Principles of Economics', 140),
  ])
    Subject(id: code, code: code, title: title, questionCount: n),
];

final _sessions = [
  _done('MTH102', 0, 80),
  _done('MTH102', 0, 65),
  _done('CHM102', 1, 70),
  _done('PHY102', 2, 55),
  _done('MTH102', 2, 90),
  _done('GST112', 2, 75),
  _done('CHM102', 9, 60),
];

const _stats = StudentStats(
  totalExams: 18,
  averageScore: 72,
  bestScore: 90,
  totalCorrect: 260,
  totalAnswered: 360,
  perSubject: [
    SubjectStats(
        subjectCode: 'MTH102', attempts: 7, averageScore: 74, bestScore: 90),
    SubjectStats(
        subjectCode: 'CHM102', attempts: 4, averageScore: 65, bestScore: 70),
  ],
);

Widget _home({required bool fresh}) => HomeView(
      firstName: fresh ? 'Tolu' : 'Adaeze',
      emailConfirmed: !fresh,
      streak: fresh ? 0 : 4,
      sessions: fresh ? const [] : _sessions,
      stats: fresh ? null : _stats,
      mySubjects: fresh ? const [] : _subjects,
      inProgress: null,
      today: _today,
      onRefresh: () async {},
      onContinue: (_) {},
      onStart: (_) {},
      onPickSubjects: () {},
      onStreak: () {},
      onHistory: () {},
      onSeeAll: () {},
      onVerify: () {},
    );

const _tabs = [
  AppNavDestination(icon: HugeIcons.strokeRoundedHome01, label: 'Home'),
  AppNavDestination(icon: HugeIcons.strokeRoundedNoteEdit, label: 'Practice'),
  AppNavDestination(icon: HugeIcons.strokeRoundedClock01, label: 'History'),
  AppNavDestination(icon: HugeIcons.strokeRoundedUser, label: 'Profile'),
];

void main() {
  test('week chart counts exams per weekday in this week only', () {
    final counts = WeekChart.countsFor(_sessions, _today);
    // Mon 30 Nov, Tue 1 Dec, Wed 2 Dec (today); 9 days ago is last week.
    expect(counts, [3, 1, 2, 0, 0, 0, 0]);
  });

  testWidgets('home shows only the first 3 subjects (MOBILE-9)',
      (tester) async {
    tester.view.physicalSize = const Size(393, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: _home(fresh: false)));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('MTH102'), findsOneWidget);
    expect(find.text('PHY102'), findsOneWidget);
    expect(find.text('GST112'), findsNothing);
    expect(find.text('See all'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new student sees a pick-subjects card and empty week',
      (tester) async {
    tester.view.physicalSize = const Size(360, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: _home(fresh: true)));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Pick subjects'), findsOneWidget);
    expect(find.text('Take your first practice test.'), findsOneWidget);
    expect(find.text('Your subjects'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('render home to build/home/', (tester) async {
    final loader = FontLoader(AppTypography.brandFamily)
      ..addFont(rootBundle.load('assets/fonts/Satoshi-Variable.ttf'));
    await loader.load();

    for (final (name, size, fresh) in [
      ('active-large', const Size(393, 1900), false),
      ('active-small', const Size(360, 1900), false),
      ('new-large', const Size(393, 1200), true),
    ]) {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: key,
            child: Material(
              child: Stack(
                children: [
                  _home(fresh: fresh),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: AppNavBar(
                      destinations: _tabs,
                      currentIndex: 0,
                      onSelected: (_) {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        final context = key.currentContext!;
        await precacheImage(AssetImage(CloudPose.think.asset), context);
        for (final o in ['books', 'clock']) {
          await precacheImage(
            AssetImage('assets/images/objects/$o.webp'),
            context,
          );
        }
      });
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/home').createSync(recursive: true);
        File('build/home/$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
    tester.view.reset();
  }, skip: Platform.environment['RENDER_GOLDENS'] == null);
}
