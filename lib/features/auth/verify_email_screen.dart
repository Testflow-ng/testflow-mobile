import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/api_providers.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/theme.dart';
import 'auth_copy.dart';
import 'widgets/auth_inputs.dart';
import 'widgets/auth_shell.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  bool _checking = false;
  bool _resending = false;
  String? _notice;
  bool _noticeIsGood = false;

  void _say(String message, {bool good = false}) => setState(() {
        _notice = message;
        _noticeIsGood = good;
      });

  Future<void> _resend() async {
    final email = ref.read(authProvider).user?.email;
    if (email == null || _resending) return;
    setState(() => _resending = true);
    try {
      await ref.read(authRepositoryProvider).resendVerification(email);
      if (mounted) _say(AuthCopy.verifySent, good: true);
    } catch (error) {
      if (mounted) _say(AuthCopy.forError(error));
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  Future<void> _checkVerified() async {
    if (_checking) return;
    setState(() => _checking = true);
    await ref.read(authProvider.notifier).refreshMe();
    if (!mounted) return;
    setState(() => _checking = false);

    final auth = ref.read(authProvider);
    if (auth.isVerified) {
      context.go(auth.needsUsername ? AppRoutes.usernameSetup : AppRoutes.home);
    } else {
      _say(AuthCopy.notConfirmedYet);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(authProvider).user?.email ?? AuthCopy.email;

    return AuthShell(
      title: AuthCopy.verifyTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_notice != null)
            FormProblem(message: _notice!, info: _noticeIsGood),
          AuthLead(AuthCopy.verifyLead(email)),
          SubmitPill(
            label: AuthCopy.confirmed,
            onPressed: _checkVerified,
            busy: _checking,
          ),
          const SizedBox(height: 22),
          LinkLine(
            fontSize: 15,
            parts: [
              (AuthCopy.didntGetIt, null),
              (AuthCopy.sendLinkAgain, _resending ? () {} : _resend),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => context.go(AppRoutes.home),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: const Color(0xFF6B7385),
                textStyle: AppTypography.brand(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text(AuthCopy.skipForNow),
            ),
          ),
        ],
      ),
    );
  }
}
