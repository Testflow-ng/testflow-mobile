import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/models/subject.dart';
import 'package:testflow/core/providers/cached_provider.dart';
import 'package:testflow/core/providers/data_providers.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/subjects/subject_sheet.dart';
import 'package:testflow/shared/widgets/cloud_mascot.dart';

class _FakeSubjects extends SubjectsNotifier {
  _FakeSubjects(this.items);

  final List<Subject> items;

  @override
  Future<Cached<List<Subject>>> build() async => Cached(value: items);
}

List<Subject> _subjects(List<String> prefixes) => [
      for (final p in prefixes)
        for (final n in ['101', '102'])
          Subject(
            id: '$p$n',
            code: '$p$n',
            title: '$p course $n',
            questionCount: 40,
          ),
    ];

const _few = ['ACC', 'CHM', 'ECO', 'EGL', 'GST', 'MTH', 'PHL', 'PHY', 'STA'];

/// A long list (MOBILE-9): made-up three-letter departments, A00..., to prove
/// the sheet copes with however many the database returns.
List<String> _manyOf(int n) => [
      for (var i = 0; i < n; i++)
        '${String.fromCharCode(65 + i % 26)}${String.fromCharCode(65 + i ~/ 26)}X',
    ];
final _many = _manyOf(24);

Widget _app(List<String> prefixes) => ProviderScope(
      overrides: [
        subjectsProvider.overrideWith(() => _FakeSubjects(_subjects(prefixes))),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        debugShowCheckedModeBanner: false,
        home: const SubjectSetupScreen(),
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 800));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('Continue with nothing picked asks for one subject',
      (tester) async {
    await tester.pumpWidget(_app(_few));
    await _settle(tester);

    await tester.tap(find.text('Continue'));
    await _settle(tester);
    expect(find.text('Pick at least one subject.'), findsOneWidget);
  });

  testWidgets('tapping a department picks it and counts it', (tester) async {
    await tester.pumpWidget(_app(_few));
    await _settle(tester);

    await tester.tap(find.text('MTH'));
    await _settle(tester);
    await tester.tap(find.text('PHY'));
    await _settle(tester);
    expect(find.text('Continue with 2'), findsOneWidget);

    await tester.tap(find.text('PHY'));
    await _settle(tester);
    expect(find.text('Continue with 1'), findsOneWidget);
  });

  testWidgets('search stays above the keyboard on a small phone (MOBILE-4)',
      (tester) async {
    const screen = Size(360, 640);
    const keyboard = 300.0;
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(_many));
    await _settle(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);

    final search = find.byType(EditableText).first;
    await tester.tap(search, warnIfMissed: false);
    await tester.enterText(search, 'BAX');
    await _settle(tester);

    final box = tester.getRect(search);
    expect(box.top, greaterThanOrEqualTo(0));
    expect(box.bottom, lessThanOrEqualTo(screen.height - keyboard));
    Finder chip(String code) =>
        find.descendant(of: find.byType(Wrap), matching: find.text(code));
    expect(chip('BAX'), findsOneWidget);
    expect(chip('AAX'), findsNothing);
  });

  testWidgets('60 departments still fit: button stays on a small phone',
      (tester) async {
    const screen = Size(360, 640);
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(_manyOf(60)));
    await _settle(tester);

    final button = tester.getRect(find.byType(FilledButton));
    expect(button.bottom, lessThanOrEqualTo(screen.height));
    expect(button.top, greaterThanOrEqualTo(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('render subject setup to build/subjects/', (tester) async {
    final loader = FontLoader(AppTypography.brandFamily)
      ..addFont(rootBundle.load('assets/fonts/Satoshi-Variable.ttf'));
    await loader.load();

    for (final (name, size) in [
      ('large', const Size(393, 852)),
      ('small', const Size(360, 640)),
    ]) {
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            subjectsProvider
                .overrideWith(() => _FakeSubjects(_subjects(_many))),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            debugShowCheckedModeBanner: false,
            home: RepaintBoundary(
              key: key,
              child: const SubjectSetupScreen(),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        final context = key.currentContext!;
        await precacheImage(AssetImage(CloudPose.think.asset), context);
        await precacheImage(
          const AssetImage('assets/images/backgrounds/sky.webp'),
          context,
        );
      });
      await _settle(tester);
      for (final pick in ['AAX', 'CAX', 'DAX']) {
        await tester.tap(find.text(pick));
        await _settle(tester);
      }
      await tester.pump(const Duration(seconds: 1));

      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/subjects').createSync(recursive: true);
        File('build/subjects/$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
    tester.view.reset();
  }, skip: Platform.environment['RENDER_GOLDENS'] == null);
}
