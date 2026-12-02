import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/auth/forgot_password_screen.dart';
import 'package:testflow/features/auth/login_screen.dart';
import 'package:testflow/features/auth/register_screen.dart';
import 'package:testflow/features/auth/username_sheet_screen.dart';
import 'package:testflow/features/auth/verify_email_screen.dart';
import 'package:testflow/shared/widgets/cloud_mascot.dart';

/// Renders log in and sign-up to `build/auth/`, empty and with every field
/// error showing. Opt-in; see the other *_composition_test files:
///
///     RENDER_GOLDENS=1 flutter test test/auth_composition_test.dart
final _enabled = Platform.environment['RENDER_GOLDENS'] != null;

void main() {
  setUpAll(() async {
    final loader = FontLoader(AppTypography.brandFamily)
      ..addFont(rootBundle.load('assets/fonts/Satoshi-Variable.ttf'));
    await loader.load();
  });

  for (final (size, tag) in [
    (const Size(393, 852), ''),
    (const Size(360, 640), 'small-'),
  ]) {
    for (final (name, screen) in [
      ('signup', const RegisterScreen()),
      ('login', const LoginScreen()),
      ('username', const UsernameSheetScreen()),
      ('forgot', const ForgotPasswordScreen()),
      ('verify', const VerifyEmailScreen()),
    ]) {
      testWidgets('$tag$name screen', (tester) async {
        tester.view.physicalSize = size * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);

        final key = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.light(),
              debugShowCheckedModeBanner: false,
              home: RepaintBoundary(key: key, child: screen),
            ),
          ),
        );
        await tester.runAsync(() async {
          await precacheImage(
              AssetImage(CloudPose.wave.asset), key.currentContext!);
          await Future<void>.delayed(const Duration(milliseconds: 300));
        });
        await tester.pump(const Duration(milliseconds: 800));

        Future<void> shoot(String label) async {
          await tester.runAsync(() async {
            final boundary = key.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: 2);
            final bytes =
                await image.toByteData(format: ui.ImageByteFormat.png);
            Directory('build/auth').createSync(recursive: true);
            File('build/auth/$tag$name-$label.png')
                .writeAsBytesSync(bytes!.buffer.asUint8List());
          });
        }

        await shoot('empty');
        final fields = find.byType(EditableText);
        final count = fields.evaluate().length;
        if (count >= 2) {
          await tester.enterText(fields.at(count - 2), 'not-an-email');
        }
        if (count >= 1) await tester.enterText(fields.last, 'a!');
        await tester.tap(find.byType(FilledButton).first);
        await tester.pump(const Duration(milliseconds: 800));
        await tester.pump(const Duration(milliseconds: 300));
        await shoot('errors');
      }, skip: !_enabled);
    }
  }
}
