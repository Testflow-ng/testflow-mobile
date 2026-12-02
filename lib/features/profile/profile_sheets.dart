import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/auth/google_auth.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/cloud_mascot.dart';
import '../../shared/widgets/cloud_sheet.dart';
import '../../shared/widgets/one_line_text.dart';
import '../auth/auth_copy.dart';
import '../auth/widgets/auth_inputs.dart';
import 'profile_copy.dart';
import 'widgets/profile_list.dart';

/// Opens [child] as a drag-down sheet over the nav bar, lifted above the
/// keyboard (RULE.md MOBILE-4).
Future<T?> showProfileSheet<T>(BuildContext context, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    // The root navigator, or the floating nav bar covers the sheet.
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x6B061633),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: SingleChildScrollView(child: child),
    ),
  );
}

enum PhotoChoice { camera, gallery, remove }

/// Take a photo, pick one, or remove the current one.
class PhotoSheet extends StatelessWidget {
  const PhotoSheet({super.key, required this.hasPhoto});

  final bool hasPhoto;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    void pick(PhotoChoice c) => Navigator.of(context).pop(c);
    return Container(
      decoration: const BoxDecoration(
        color: Pastels.page,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(20, 10, 20, 24 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFD5DBE5),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          const SizedBox(height: 18),
          OneLineText(
            ProfileCopy.photoTitle,
            alignment: Alignment.center,
            style: AppTypography.brand(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Pastels.ink,
            ),
          ),
          const SizedBox(height: 18),
          ProfileList(
            rows: [
              ProfileRow(
                icon: HugeIcons.strokeRoundedCamera01,
                pastel: Pastels.sky,
                label: ProfileCopy.takePhoto,
                onTap: () => pick(PhotoChoice.camera),
              ),
              ProfileRow(
                icon: HugeIcons.strokeRoundedImage01,
                pastel: Pastels.mint,
                label: ProfileCopy.choosePhoto,
                onTap: () => pick(PhotoChoice.gallery),
              ),
              if (hasPhoto)
                ProfileRow(
                  icon: HugeIcons.strokeRoundedDelete02,
                  pastel: const Pastel(Color(0xFFFFE4DE), Color(0xFFC4320A)),
                  label: ProfileCopy.removePhoto,
                  onTap: () => pick(PhotoChoice.remove),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shared busy/error handling for the form sheets.
mixin _SheetAction<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool busy = false;
  String? problem;

  String messageFor(Object e) {
    if (e is ApiException && e.code == 'GOOGLE_MISMATCH') return e.message;
    return AuthCopy.forError(e);
  }

  /// Runs [action]; closes the sheet when it works, shows the problem when
  /// it doesn't.
  Future<void> run(Future<void> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      problem = null;
    });
    try {
      await action();
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          problem = messageFor(e);
        });
      }
    }
  }
}

class NameSheet extends ConsumerStatefulWidget {
  const NameSheet({super.key, required this.current});

  final String current;

  @override
  ConsumerState<NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends ConsumerState<NameSheet>
    with _SheetAction<NameSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    run(() => ref
        .read(authProvider.notifier)
        .updateProfile(fullName: _name.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return CloudSheet(
      title: ProfileCopy.nameTitle,
      lead: ProfileCopy.nameLead,
      handle: true,
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PillField(
              controller: _name,
              hint: AuthCopy.fullName,
              validator: AuthCopy.fullNameField,
              autofillHints: const [AutofillHints.name],
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
            ),
            if (problem != null) FormProblem(message: problem!),
            const SizedBox(height: 18),
            SubmitPill(label: ProfileCopy.save, busy: busy, onPressed: _save),
          ],
        ),
      ),
    );
  }
}

class PasswordSheet extends ConsumerStatefulWidget {
  const PasswordSheet({super.key});

  @override
  ConsumerState<PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends ConsumerState<PasswordSheet>
    with _SheetAction<PasswordSheet> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    run(() => ref.read(authProvider.notifier).changePassword(
          currentPassword: _current.text,
          newPassword: _next.text,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return CloudSheet(
      title: ProfileCopy.passwordTitle,
      lead: ProfileCopy.passwordLead,
      pose: CloudPose.think,
      handle: true,
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PasswordPillField(
              controller: _current,
              hint: ProfileCopy.currentPassword,
              validator: AuthCopy.loginPassword,
              autofillHints: const [AutofillHints.password],
            ),
            const SizedBox(height: 12),
            PasswordPillField(
              controller: _next,
              hint: ProfileCopy.newPassword,
              validator: AuthCopy.newPassword,
              autofillHints: const [AutofillHints.newPassword],
              onSubmitted: (_) => _save(),
            ),
            if (problem != null) FormProblem(message: problem!),
            const SizedBox(height: 18),
            SubmitPill(label: ProfileCopy.save, busy: busy, onPressed: _save),
          ],
        ),
      ),
    );
  }
}

class SignOutSheet extends ConsumerStatefulWidget {
  const SignOutSheet({super.key});

  @override
  ConsumerState<SignOutSheet> createState() => _SignOutSheetState();
}

class _SignOutSheetState extends ConsumerState<SignOutSheet>
    with _SheetAction<SignOutSheet> {
  @override
  Widget build(BuildContext context) {
    return CloudSheet(
      title: ProfileCopy.signOutTitle,
      lead: ProfileCopy.signOutLead,
      pose: CloudPose.sad,
      handle: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SubmitPill(
            label: ProfileCopy.signOut,
            busy: busy,
            onPressed: () => run(ref.read(authProvider.notifier).signOut),
          ),
          const SizedBox(height: 8),
          _QuietButton(
            label: ProfileCopy.staySignedIn,
            onTap: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}

class DeleteAccountSheet extends ConsumerStatefulWidget {
  const DeleteAccountSheet({super.key});

  @override
  ConsumerState<DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<DeleteAccountSheet>
    with _SheetAction<DeleteAccountSheet> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _withPassword() {
    if (!_form.currentState!.validate()) return;
    run(() => ref
        .read(authProvider.notifier)
        .deleteAccount(password: _password.text));
  }

  void _withGoogle() {
    run(() async {
      final token = await GoogleAuth.idToken();
      // Closing Google's sheet isn't an error: stay here, nothing changes.
      if (token == null) throw const _Cancelled();
      await ref.read(authProvider.notifier).deleteAccount(googleIdToken: token);
    }).ignore();
  }

  @override
  String messageFor(Object e) => e is _Cancelled ? '' : super.messageFor(e);

  @override
  Widget build(BuildContext context) {
    final shown = problem == null || problem!.isEmpty ? null : problem;
    return CloudSheet(
      title: ProfileCopy.deleteTitle,
      lead: ProfileCopy.deleteLead,
      pose: CloudPose.sad,
      handle: true,
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PasswordPillField(
              controller: _password,
              validator: AuthCopy.loginPassword,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _withPassword(),
            ),
            if (shown != null) FormProblem(message: shown),
            const SizedBox(height: 18),
            SubmitPill(
              label: ProfileCopy.deleteButton,
              busy: busy,
              onPressed: _withPassword,
            ),
            const OrDivider(),
            GoogleButton(onPressed: busy ? null : _withGoogle),
            const SizedBox(height: 8),
            _QuietButton(
              label: ProfileCopy.keepAccount,
              onTap: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cancelled implements Exception {
  const _Cancelled();
}

class _QuietButton extends StatelessWidget {
  const _QuietButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: Pastels.ink,
          shape: const StadiumBorder(),
        ),
        child: Text(
          label,
          style: AppTypography.brand(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Pastels.ink,
          ),
        ),
      ),
    );
  }
}
