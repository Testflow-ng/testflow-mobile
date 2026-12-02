import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/auth_provider.dart';
import '../../core/router/app_router.dart';
import 'auth_copy.dart';
import 'widgets/auth_flow.dart';
import 'widgets/auth_inputs.dart';
import 'widgets/auth_shell.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with AuthFlow<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  bool get loggingIn => false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await run(AuthBusy.email, () async {
      await ref.read(authProvider.notifier).register(
            fullName: _name.text.trim(),
            email: _email.text.trim(),
            password: _password.text,
          );
      return true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: AuthCopy.signUpTitle,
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
                controller: _name,
                hint: AuthCopy.fullName,
                autofillHints: const [AutofillHints.name],
                textCapitalization: TextCapitalization.words,
                validator: AuthCopy.fullNameField,
              ),
              const SizedBox(height: 10),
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
                validator: AuthCopy.newPassword,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 22),
              SubmitPill(
                label: AuthCopy.createAccount,
                onPressed: _submit,
                busy: busy == AuthBusy.email,
              ),
              const SizedBox(height: 18),
              LinkLine(
                fontSize: 12.5,
                parts: [
                  (AuthCopy.termsLead, null),
                  (AuthCopy.terms, () => open(AuthCopy.termsUrl)),
                  (AuthCopy.termsAnd, null),
                  (AuthCopy.privacy, () => open(AuthCopy.privacyUrl)),
                  ('.', null),
                ],
              ),
              const SizedBox(height: 22),
              LinkLine(
                fontSize: 15,
                parts: [
                  (AuthCopy.haveAccount, null),
                  (
                    AuthCopy.logIn,
                    () => context.pushReplacement(AppRoutes.login),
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
