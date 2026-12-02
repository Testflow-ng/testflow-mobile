import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/api_providers.dart';
import '../../core/router/app_router.dart';
import '../../shared/widgets/cloud_mascot.dart';
import 'auth_copy.dart';
import 'widgets/auth_inputs.dart';
import 'widgets/auth_shell.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).forgotPassword(_email.text.trim());
    } catch (_) {
      // Same screen either way, so it never reveals whether an account exists.
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _sent = true;
      });
    }
  }

  void _toLogIn() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.login);

  @override
  Widget build(BuildContext context) {
    if (_sent) {
      return AuthShell(
        title: AuthCopy.sentTitle,
        pose: CloudPose.celebrate,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthLead(AuthCopy.sentLead(_email.text.trim())),
            SubmitPill(label: AuthCopy.backToLogIn, onPressed: _toLogIn),
            const SizedBox(height: 22),
            LinkLine(
              fontSize: 15,
              parts: [
                (AuthCopy.didntGetIt, null),
                (AuthCopy.sendAgain, () => setState(() => _sent = false)),
              ],
            ),
          ],
        ),
      );
    }

    return AuthShell(
      title: AuthCopy.forgotTitle,
      pose: CloudPose.think,
      onBack: _toLogIn,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthLead(AuthCopy.forgotLead),
            PillField(
              controller: _email,
              hint: AuthCopy.email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.done,
              validator: AuthCopy.emailField,
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 22),
            SubmitPill(
              label: AuthCopy.sendResetLink,
              onPressed: _submit,
              busy: _busy,
            ),
            const SizedBox(height: 22),
            LinkLine(
              fontSize: 15,
              parts: [
                (AuthCopy.remembered, null),
                (AuthCopy.logIn, _toLogIn),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
