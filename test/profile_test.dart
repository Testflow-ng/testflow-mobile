import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/models/user.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/profile/profile_screen.dart';
import 'package:testflow/features/profile/profile_sheets.dart';
import 'package:testflow/shared/widgets/cloud_mascot.dart';

const _user = User(
  id: 'u1',
  fullName: 'Adaeze Okafor',
  username: 'adaeze',
  email: 'ada@example.com',
  role: 'student',
  streakCount: 4,
  pinnedSubjects: ['a', 'b', 'c'],
  showOnLeaderboard: true,
  isEmailVerified: true,
);

Widget _view({
  User user = _user,
  bool reminders = true,
  int waiting = 0,
  Map<String, int>? taps,
  ValueChanged<bool>? onReminders,
}) {
  void hit(String k) => taps?[k] = (taps[k] ?? 0) + 1;
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: ProfileView(
      user: user,
      uploading: false,
      level: 3,
      levelProgress: 0.6,
      xpToNext: 120,
      streak: 4,
      downloads: 2,
      downloadsSize: '3.4 MB',
      waitingToUpload: waiting,
      reminders: reminders,
      version: '2.1.0',
      onPhoto: () => hit('photo'),
      onName: () => hit('name'),
      onShare: () => hit('share'),
      onProgress: () => hit('progress'),
      onSubjects: () => hit('subjects'),
      onDownloads: () => hit('downloads'),
      onReminders: onReminders ?? (_) {},
      onPassword: () => hit('password'),
      onLink: (url) => hit(url.contains('privacy')
          ? 'privacy'
          : url.contains('terms')
              ? 'terms'
              : 'support'),
      onInvite: () => hit('invite'),
      onRate: () => hit('rate'),
      onSignOut: () => hit('signout'),
      onDelete: () => hit('delete'),
    ),
  );
}

Widget _sheet(Widget sheet) => ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFF8FB4F0),
          body: Align(
            alignment: Alignment.bottomCenter,
            child: SingleChildScrollView(child: sheet),
          ),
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
  for (final (w, h) in [(360.0, 640.0), (393.0, 852.0)]) {
    testWidgets('every row works at ${w.toInt()}', (tester) async {
      _size(tester, w, h);
      final taps = <String, int>{};
      await tester.pumpWidget(_view(taps: taps));
      await _settle(tester);
      expect(tester.takeException(), isNull);

      expect(find.text('Adaeze Okafor'), findsOneWidget);
      expect(find.text('@adaeze'), findsOneWidget);
      expect(find.text('A'), findsOneWidget, reason: 'initial without a photo');
      expect(find.text('Level 3'), findsOneWidget);
      expect(find.text('120 XP to level 4'), findsOneWidget);
      expect(find.text('4 day streak'), findsOneWidget);

      await tester.tap(find.text('A'));
      await tester.tap(find.text('Adaeze Okafor'));
      await tester.tap(find.byTooltip('Share'));
      await tester.tap(find.text('Level 3'));

      for (final (label, key) in [
        ('My subjects', 'subjects'),
        ('Downloads', 'downloads'),
        ('Change password', 'password'),
        ('Contact support', 'support'),
        ('Privacy policy', 'privacy'),
        ('Terms of service', 'terms'),
        ('Invite a friend', 'invite'),
        ('Rate TestFlow', 'rate'),
        ('Sign out', 'signout'),
        ('Delete account', 'delete'),
      ]) {
        final f = find.text(label);
        await tester.scrollUntilVisible(f, 200);
        await tester.ensureVisible(f);
        await _settle(tester);
        await tester.tap(f);
        expect(taps[key], 1, reason: label);
      }
      expect(
        [taps['photo'], taps['name'], taps['share'], taps['progress']],
        [1, 1, 1, 1],
      );
      expect(find.text('TestFlow 2.1.0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the reminders row flips the switch', (tester) async {
    _size(tester, 393, 852);
    bool? asked;
    await tester
        .pumpWidget(_view(reminders: true, onReminders: (v) => asked = v));
    await _settle(tester);
    await tester.tap(find.text('Evening reminders'));
    expect(asked, isFalse);
  });

  testWidgets('subject count and pending uploads show on their rows', (
    tester,
  ) async {
    _size(tester, 393, 852);
    await tester.pumpWidget(_view(waiting: 2));
    await _settle(tester);
    expect(find.text('3 subjects'), findsOneWidget);
    expect(find.text('2 subjects, 3.4 MB'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('no username hides the handle', (tester) async {
    _size(tester, 393, 852);
    const noHandle = User(
      id: 'u2',
      fullName: 'Tunde',
      email: 't@example.com',
      role: 'student',
      streakCount: 0,
      pinnedSubjects: [],
      showOnLeaderboard: true,
      isEmailVerified: true,
    );
    await tester.pumpWidget(_view(user: noHandle));
    await _settle(tester);
    expect(find.textContaining('@'), findsNothing);
    expect(find.text("Pick what you're studying"), findsOneWidget);
  });

  testWidgets('photo sheet offers remove only when there is a photo', (
    tester,
  ) async {
    _size(tester, 393, 852);
    await tester.pumpWidget(_sheet(const PhotoSheet(hasPhoto: false)));
    await _settle(tester);
    expect(find.text('Take a photo'), findsOneWidget);
    expect(find.text('Choose from your photos'), findsOneWidget);
    expect(find.text('Remove photo'), findsNothing);
    await tester.pumpWidget(_sheet(const PhotoSheet(hasPhoto: true)));
    await _settle(tester);
    expect(find.text('Remove photo'), findsOneWidget);
  });

  testWidgets('name sheet needs a full name', (tester) async {
    _size(tester, 393, 852);
    await tester.pumpWidget(_sheet(const NameSheet(current: 'Adaeze Okafor')));
    await _settle(tester);
    expect(find.text('Adaeze Okafor'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), ' ');
    await tester.tap(find.text('Save'));
    await _settle(tester);
    expect(find.text('Enter your full name.'), findsOneWidget);
  });

  testWidgets('password sheet checks both fields', (tester) async {
    _size(tester, 393, 852);
    await tester.pumpWidget(_sheet(const PasswordSheet()));
    await _settle(tester);
    expect(find.text('Current password'), findsOneWidget);
    expect(find.text('New password'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).at(1), 'short');
    await tester.tap(find.text('Save'));
    await _settle(tester);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(
      find.text('Use at least 8 characters, with a letter and a number.'),
      findsOneWidget,
    );
  });

  testWidgets('delete sheet asks for the password or Google', (tester) async {
    _size(tester, 393, 852);
    await tester.pumpWidget(_sheet(const DeleteAccountSheet()));
    await _settle(tester);
    expect(find.text('Delete your account?'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Keep my account'), findsOneWidget);
    await tester.tap(find.text('Delete my account'));
    await _settle(tester);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  // RULE.md MOBILE-4: the field stays above the keyboard on the small phone.
  for (final (name, sheet) in [
    ('name', const NameSheet(current: 'Ada')),
    ('password', const PasswordSheet()),
    ('delete', const DeleteAccountSheet()),
  ]) {
    testWidgets('$name sheet keeps its field above the keyboard', (
      tester,
    ) async {
      const screen = Size(360, 640);
      const keyboard = 300.0;
      tester.view.physicalSize = screen;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => showProfileSheet<void>(context, sheet),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await _settle(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
      final fields = find.byType(EditableText);
      for (var i = 0; i < fields.evaluate().length; i++) {
        await tester.tap(fields.at(i), warnIfMissed: false);
        await _settle(tester);
        await tester.enterText(fields.at(i), 'typing');
        await _settle(tester);
        final box = tester.getRect(fields.at(i));
        expect(box.top, greaterThanOrEqualTo(0));
        expect(box.bottom, lessThanOrEqualTo(screen.height - keyboard));
      }
    });
  }

  testWidgets('render profile to build/profile/', (tester) async {
    final loader = FontLoader(AppTypography.brandFamily)
      ..addFont(rootBundle.load('assets/fonts/Satoshi-Variable.ttf'));
    await loader.load();

    for (final (name, widget, w, h) in [
      ('profile-393', _view(waiting: 2), 393.0, 1400.0),
      ('profile-360', _view(), 360.0, 640.0),
      ('photo', _sheet(const PhotoSheet(hasPhoto: true)), 393.0, 852.0),
      ('name', _sheet(const NameSheet(current: 'Adaeze Okafor')), 393.0, 852.0),
      ('password', _sheet(const PasswordSheet()), 393.0, 852.0),
      ('signout', _sheet(const SignOutSheet()), 393.0, 852.0),
      ('delete', _sheet(const DeleteAccountSheet()), 393.0, 852.0),
    ]) {
      tester.view.physicalSize = Size(w, h) * 2;
      tester.view.devicePixelRatio = 2;
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: key, child: widget));
      await tester.runAsync(() async {
        for (final asset in [
          CloudPose.wave.asset,
          CloudPose.think.asset,
          CloudPose.sad.asset,
          'assets/images/objects/trophy.webp',
          'assets/images/backgrounds/sky.webp',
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
        Directory('build/profile').createSync(recursive: true);
        File('build/profile/$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
    tester.view.reset();
  }, skip: Platform.environment['RENDER_GOLDENS'] == null);
}
