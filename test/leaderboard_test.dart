import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/models/subject.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/leaderboard/leaderboard_screen.dart';
import 'package:testflow/shared/widgets/cloud_mascot.dart';

const _subject = Subject(
  id: 's1',
  code: 'MTH102',
  title: 'Elementary Mathematics II',
  questionCount: 210,
);

final _entries = [
  for (var i = 0; i < 12; i++)
    LeaderboardEntry(
      username: i.isEven ? 'student$i' : null,
      fullName: 'Student Number $i',
      score: 98 - i * 4,
      totalQuestions: 20,
      timeTaken: 9 + i,
    ),
];

Widget _view({List<LeaderboardEntry>? entries, bool failed = false}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LeaderboardView(
        subject: _subject,
        entries: entries,
        failed: failed,
        onBack: () {},
        onRetry: () {},
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  for (final (w, h) in [(360.0, 640.0), (393.0, 852.0)]) {
    testWidgets('podium and rows at ${w.toInt()}', (tester) async {
      tester.view.physicalSize = Size(w, h) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_view(entries: _entries));
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('@student0'), findsOneWidget);
      expect(find.text('98%'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Student Number 11'), 200);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('one or two entries still fit the podium', (tester) async {
    await tester.pumpWidget(_view(entries: _entries.take(1).toList()));
    await _settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('@student0'), findsOneWidget);
  });

  testWidgets('empty and failed states', (tester) async {
    await tester.pumpWidget(_view(entries: const []));
    await _settle(tester);
    expect(find.text('No scores yet.'), findsOneWidget);
    await tester.pumpWidget(_view(failed: true));
    await _settle(tester);
    expect(find.text("Can't load the leaderboard."), findsOneWidget);
  });

  testWidgets('render leaderboard to build/leaderboard/', (tester) async {
    final loader = FontLoader(AppTypography.brandFamily)
      ..addFont(rootBundle.load('assets/fonts/Satoshi-Variable.ttf'));
    await loader.load();
    tester.view.physicalSize = const Size(393, 1200) * 2;
    tester.view.devicePixelRatio = 2;
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(key: key, child: _view(entries: _entries)),
    );
    await tester.runAsync(() async {
      await precacheImage(
          AssetImage(CloudPose.wave.asset), key.currentContext!);
    });
    await _settle(tester);
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/leaderboard').createSync(recursive: true);
      File('build/leaderboard/leaderboard.png')
          .writeAsBytesSync(bytes!.buffer.asUint8List());
    });
    tester.view.reset();
  }, skip: Platform.environment['RENDER_GOLDENS'] == null);
}
