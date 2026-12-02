import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/auth_provider.dart';
import '../../core/router/app_router.dart';
import '../../shared/widgets/cloud_sheet.dart';
import 'auth_copy.dart';
import 'widgets/auth_inputs.dart';

/// Setup step 1 of 2. Every new account picks a username before going on; the
/// sheet stays until one is saved.
class UsernameSheetScreen extends StatelessWidget {
  const UsernameSheetScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const CloudSkyPage(sheet: UsernameSheet());
}

class UsernameSheet extends ConsumerStatefulWidget {
  const UsernameSheet({super.key});

  @override
  ConsumerState<UsernameSheet> createState() => _UsernameSheetState();
}

class _UsernameSheetState extends ConsumerState<UsernameSheet> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _username.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await ref
          .read(authProvider.notifier)
          .setUsername(_username.text.trim().toLowerCase());
      if (!mounted) return;
      // A brand-new account (email or Google) has no subjects yet.
      final hasSubjects =
          ref.read(authProvider).user?.pinnedSubjects.isNotEmpty ?? false;
      hasSubjects
          ? context.go(AppRoutes.home)
          : context.go(AppRoutes.subjectSetup);
    } catch (error) {
      if (mounted) setState(() => _problem = AuthCopy.forError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CloudSheet(
      title: AuthCopy.usernameTitle.replaceAll('\n', ' '),
      lead: AuthCopy.usernameLead,
      step: 1,
      steps: 2,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_problem != null) FormProblem(message: _problem!),
            PillField(
              controller: _username,
              hint: AuthCopy.username,
              autofillHints: const [AutofillHints.newUsername],
              textInputAction: TextInputAction.done,
              validator: AuthCopy.usernameField,
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            SubmitPill(
              label: AuthCopy.continueLabel,
              onPressed: _submit,
              busy: _busy,
            ),
          ],
        ),
      ),
    );
  }
}
