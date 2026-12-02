import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/auth/forgot_password_screen.dart';
import 'package:testflow/features/auth/login_screen.dart';
import 'package:testflow/features/auth/register_screen.dart';
import 'package:testflow/features/auth/username_sheet_screen.dart';

/// RULE.md MOBILE-4: with the keyboard up, the field being typed in is fully
/// visible above it, on the smallest phone we support.
void main() {
  const screen = Size(360, 640);
  const keyboard = 300.0;

  for (final (name, page) in [
    ('sign-up', const RegisterScreen()),
    ('log in', const LoginScreen()),
    ('username sheet', const UsernameSheetScreen()),
    ('forgot password', const ForgotPasswordScreen()),
  ]) {
    testWidgets('$name keeps the focused field above the keyboard',
        (tester) async {
      tester.view.physicalSize = screen;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(theme: AppTheme.light(), home: page),
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));

      tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
      final fields = find.byType(EditableText);
      for (var i = 0; i < fields.evaluate().length; i++) {
        await tester.tap(fields.at(i), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 800));
        await tester.enterText(fields.at(i), 'typing');
        await tester.pump(const Duration(milliseconds: 800));

        final box = tester.getRect(fields.at(i));
        expect(box.top, greaterThanOrEqualTo(0),
            reason: 'field $i is above the screen');
        expect(
          box.bottom,
          lessThanOrEqualTo(screen.height - keyboard),
          reason: 'field $i is hidden behind the keyboard',
        );
      }
    });
  }
}
