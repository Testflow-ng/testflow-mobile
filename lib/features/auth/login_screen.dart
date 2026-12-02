import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/auth_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/theme.dart';
import 'auth_copy.dart';
import 'widgets/auth_flow.dart';
import 'widgets/auth_inputs.dart';
import 'widgets/auth_shell.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with AuthFlow<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  bool get loggingIn => true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await run(AuthBusy.email, () async {
      await ref.read(authProvider.notifier).login(
            email: _email.text.trim(),
            password: _password.text,
          );
      return true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: AuthCopy.logInTitle,
      onBack: back,
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (problem != null) FormProblem(message: problem!),
              GoogleButton(
                onPressed: google,
                busy: busy == AuthBusy.google,
              ),
              const OrDivider(),
              PillField(
                controller: _email,
                hint: AuthCopy.email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: AuthCopy.emailField,
              ),
              const SizedBox(height: 10),
              PasswordPillField(
                controller: _password,
                validator: AuthCopy.loginPassword,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _submit(),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.push(AppRoutes.forgotPassword),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(48, 48),
                    textStyle: AppTypography.brand(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text(AuthCopy.forgotPassword),
                ),
              ),
              const SizedBox(height: 6),
              SubmitPill(
                label: AuthCopy.logIn,
                onPressed: _submit,
                busy: busy == AuthBusy.email,
              ),
              const SizedBox(height: 26),
              LinkLine(
                fontSize: 15,
                parts: [
                  (AuthCopy.newHere, null),
                  (
                    AuthCopy.createOne,
                    () => context.pushReplacement(AppRoutes.register),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
