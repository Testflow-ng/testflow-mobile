import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/models/subject.dart';
import 'package:testflow/core/offline/offline_providers.dart';
import 'package:testflow/core/providers/data_providers.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/home/widgets/start_exam_sheet.dart';
import 'package:testflow/features/practice/practice_screen.dart';
import 'package:testflow/features/subjects/all_subjects_screen.dart';
import 'package:testflow/shared/widgets/cloud_mascot.dart';
import 'package:testflow/shared/widgets/round_back_button.dart';

Subject _s(String code, String title, int n, {String? level}) => Subject(
      id: code,
      code: code,
      title: title,
      questionCount: n,
      level: level,
    );

final _mine = [
  _s('MTH102', 'Elementary Mathematics II', 210, level: '100'),
  _s('CHM102', 'Introduction to Organic Chemistry', 123, level: '100'),
  _s('PHY102', 'General Physics II', 160, level: '100'),
  _s('GST112', 'Use of English', 90, level: '100'),
  _s('ECO102', 'Principles of Economics', 140, level: '100'),
];

final _all = [
  ..._mine,
  _s('MTH201', 'Mathematical Methods', 180, level: '200'),
  _s('CSC201', 'Computer Programming', 150, level: '200'),
  _s('ENG301', 'Engineering Maths', 120, level: '300'),
  _s('PUT001', 'Post-UTME English', 300, level: 'post-utme'),
];

Widget _practice(List<Subject>? mine) => MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PracticeView(
        mySubjects: mine,
        loadFailed: false,
        perSubject: const [],
        emailConfirmed: true,
        onRefresh: () async {},
        onStart: (_) {},
        onBrowse: () {},
        onPickSubjects: () {},
        onVerify: () {},
      ),
    );

Widget _allPage(List<Subject> all, {ValueChanged<Subject>? onPin}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AllSubjectsView(
        subjects: all,
        loadFailed: false,
        pinned: {_mine.first.id},
        onRetry: () {},
        onTogglePin: onPin ?? (_) {},
        onStart: (_) {},
        onBack: () {},
      ),
    );

Widget _sheet(Subject subject, List<SubjectTopic> topics) => ProviderScope(
      overrides: [
        subjectTopicsProvider.overrideWith((ref, id) async => topics),
        isDownloadedProvider.overrideWith((ref, id) => false),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: SingleChildScrollView(
              child: StartExamSheet(subject: subject),
            ),
          ),
        ),
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void _tall(WidgetTester tester, [double height = 2400]) {
  tester.view.physicalSize = Size(393, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('Practice tab', () {
    testWidgets('lists every picked subject and search filters them',
        (tester) async {
      _tall(tester);
      await tester.pumpWidget(_practice(_mine));
      await _settle(tester);
      for (final s in _mine) {
        expect(find.text(s.code), findsOneWidget);
      }
      await tester.enterText(find.byType(EditableText), 'physics');
      await _settle(tester);
      expect(find.text('PHY102'), findsOneWidget);
      expect(find.text('MTH102'), findsNothing);
    });

    testWidgets('opened from Home it has a back button', (tester) async {
      var back = false;
      await tester.pumpWidget(
        MaterialApp(
          home: PracticeView(
            mySubjects: _mine,
            loadFailed: false,
            perSubject: const [],
            emailConfirmed: true,
            onRefresh: () async {},
            onStart: (_) {},
            onBrowse: () {},
            onPickSubjects: () {},
            onVerify: () {},
            onBack: () => back = true,
          ),
        ),
      );
      await _settle(tester);
      await tester.tap(find.byType(RoundBackButton));
      expect(back, isTrue);
    });

    testWidgets('as a tab it has no back button', (tester) async {
      await tester.pumpWidget(_practice(_mine));
      await _settle(tester);
      expect(find.byType(RoundBackButton), findsNothing);
    });

    testWidgets('no subjects yet offers to pick some', (tester) async {
      await tester.pumpWidget(_practice(const []));
      await _settle(tester);
      expect(find.text("You haven't picked any subjects yet."), findsOneWidget);
      expect(find.text('Pick subjects'), findsOneWidget);
    });
  });

  group('All subjects', () {
    test('level chips come from the data, in order', () {
      final levels = [
        for (final l in ['300', 'post-utme', '100', '200'])
          _s('X$l', 'x', 1, level: l),
      ];
      expect(
        subjectLevels(levels),
        ['post-utme', '100', '200', '300'],
      );
    });

    testWidgets('a level chip filters the list', (tester) async {
      _tall(tester);
      await tester.pumpWidget(_allPage(_all));
      await _settle(tester);
      await tester.tap(find.text('All levels'));
      await _settle(tester);
      await tester.tap(find.text('200 level').last);
      await _settle(tester);
      expect(find.text('MTH201'), findsOneWidget);
      expect(find.text('MTH102'), findsNothing);
    });

    testWidgets('the star pins a subject', (tester) async {
      _tall(tester);
      Subject? pinned;
      await tester.pumpWidget(_allPage(_all, onPin: (s) => pinned = s));
      await _settle(tester);
      await tester.tap(find.byTooltip('Add to your subjects').first);
      expect(pinned, isNotNull);
    });

    testWidgets('300 subjects scroll without overflow (MOBILE-9)',
        (tester) async {
      final many = [
        for (var i = 0; i < 300; i++)
          _s('SUB${i.toString().padLeft(3, '0')}', 'Subject $i', 50,
              level: '${(i % 4 + 1) * 100}'),
      ];
      await tester.pumpWidget(_allPage(many));
      await _settle(tester);
      expect(tester.takeException(), isNull);
      await tester.fling(
          find.byType(CustomScrollView), const Offset(0, -4000), 3000);
      await _settle(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('Start sheet', () {
    const topics = [
      SubjectTopic(id: 't1', name: 'Calculus', totalQuestions: 25),
      SubjectTopic(id: 't2', name: 'Algebra', totalQuestions: 80),
    ];

    testWidgets('shows topics and caps questions to the picked topic',
        (tester) async {
      _tall(tester);
      await tester.pumpWidget(_sheet(_mine.first, topics));
      await _settle(tester);
      expect(find.text('All topics'), findsOneWidget);
      expect(find.text('50'), findsOneWidget);

      await tester.tap(find.text('All topics'));
      await _settle(tester);
      await tester.tap(find.text('Calculus').last);
      await _settle(tester);
      expect(find.text('Calculus'), findsOneWidget);
      expect(find.text('50'), findsNothing);
      expect(find.text('20'), findsOneWidget);
    });

    testWidgets('Custom time lets you set the minutes', (tester) async {
      _tall(tester);
      await tester.pumpWidget(_sheet(_mine.first, const []));
      await _settle(tester);
      await tester.tap(find.text('Custom'));
      await _settle(tester);
      expect(find.text('20 min'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('More minutes'));
      await _settle(tester);
      expect(find.text('25 min'), findsOneWidget);
      expect(find.text('20 questions in 25 minutes'), findsOneWidget);
      await tester.tap(find.text('Fast'));
      await _settle(tester);
      expect(find.text('25 min'), findsNothing);
      expect(find.text('20 questions in 10 minutes'), findsOneWidget);
    });

    testWidgets('no topics hides the topic row', (tester) async {
      _tall(tester);
      await tester.pumpWidget(_sheet(_mine.first, const []));
      await _settle(tester);
      expect(find.text('All topics'), findsNothing);
      expect(find.text('20 questions in 20 minutes'), findsOneWidget);
    });
  });

  testWidgets('render practice screens to build/practice/', (tester) async {
    final loader = FontLoader(AppTypography.brandFamily)
      ..addFont(rootBundle.load('assets/fonts/Satoshi-Variable.ttf'));
    await loader.load();

    for (final (name, widget, height) in [
      ('practice', _practice(_mine), 1500.0),
      ('all', _allPage(_all), 1100.0),
      ('sheet', _sheet(_mine.first, topics), 900.0),
      ('sheet-custom', _sheet(_mine.first, topics), 980.0),
    ]) {
      tester.view.physicalSize = Size(393, height) * 2;
      tester.view.devicePixelRatio = 2;
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: key, child: widget));
      await tester.runAsync(() async {
        await precacheImage(
          AssetImage(CloudPose.think.asset),
          key.currentContext!,
        );
      });
      await _settle(tester);
      if (name == 'sheet-custom') {
        await tester.tap(find.text('Custom'));
        await _settle(tester);
      }
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/practice').createSync(recursive: true);
        File('build/practice/$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
    tester.view.reset();
  }, skip: Platform.environment['RENDER_GOLDENS'] == null);
}

const topics = [
  SubjectTopic(id: 't1', name: 'Calculus', totalQuestions: 25),
  SubjectTopic(id: 't2', name: 'Algebra', totalQuestions: 80),
  SubjectTopic(id: 't3', name: 'Trigonometry', totalQuestions: 60),
];
