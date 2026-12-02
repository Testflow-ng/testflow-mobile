import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/router/app_router.dart';
import '../auth_copy.dart';

enum AuthBusy { none, email, google }

/// What log in and sign-up share: the Google button, where to go once the
/// student is in, and showing a problem at the top of the form.
mixin AuthFlow<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  AuthBusy busy = AuthBusy.none;
  String? problem;

  bool get loggingIn;

  /// Runs [action] with a spinner on the right button, and turns any error
  /// into a message the student can act on.
  Future<void> run(AuthBusy which, Future<bool> Function() action) async {
    if (busy != AuthBusy.none) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = which;
      problem = null;
    });
    try {
      final signedIn = await action();
      if (signedIn && mounted) goOn();
    } catch (error) {
      if (mounted) {
        setState(
            () => problem = AuthCopy.forError(error, loggingIn: loggingIn));
      }
    } finally {
      if (mounted) setState(() => busy = AuthBusy.none);
    }
  }

  Future<void> google() => run(
        AuthBusy.google,
        () => ref.read(authProvider.notifier).signInWithGoogle(),
      );

  void goOn() {
    final auth = ref.read(authProvider);
    context.go(auth.needsUsername ? AppRoutes.usernameSetup : AppRoutes.home);
  }

  /// Only when there is somewhere to go back to: log in and sign-up are now
  /// where the app starts for a signed-out student.
  VoidCallback? get back =>
      Navigator.of(context).canPop() ? () => Navigator.of(context).pop() : null;

  Future<void> open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}
