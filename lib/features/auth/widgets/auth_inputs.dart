import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/one_line_text.dart';
import '../auth_copy.dart';

const _fill = Color(0xFFF6F8FB);
const _line = Color(0xFFDCE3EE);
const _ink = Color(0xFF14161C);
const _muted = Color(0xFF6B7385);
const _errorInk = Color(0xFFC4320A);
const _errorLine = Color(0xFFF0A898);
const _height = 56.0;

/// One thin line around every field: calm grey at rest, brand blue while
/// typing, soft red on a problem (RULE.md MOBILE-3).
BoxDecoration _box({required bool focused, required bool error}) =>
    BoxDecoration(
      color: _fill,
      borderRadius: BorderRadius.circular(_height),
      border: Border.all(
        width: 1,
        color: error
            ? _errorLine
            : focused
                ? AppColors.primary
                : _line,
      ),
    );

/// The small one-line error under a field (RULE.md MOBILE-2).
class _ErrorLine extends StatelessWidget {
  const _ErrorLine(this.message);

  final String? message;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 160),
      alignment: Alignment.topLeft,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 12, 0),
              child: Semantics(
                liveRegion: true,
                child: OneLineText(
                  message!,
                  style: AppTypography.brand(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _errorInk,
                  ),
                ),
              ),
            ),
    );
  }
}

/// The text box inside a field, without Material's own border or error text.
class _Input extends StatelessWidget {
  const _Input({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onChanged,
    this.obscure = false,
    this.keyboardType,
    this.autofillHints,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool obscure;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscure,
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      maxLines: 1,
      cursorColor: AppColors.primary,
      scrollPadding: const EdgeInsets.only(bottom: 120),
      style: AppTypography.brand(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: _ink,
      ),
      // The pill around the field draws the one border; switch off every
      // border and fill the app theme would otherwise add inside it.
      decoration: InputDecoration(
        isCollapsed: true,
        filled: false,
        contentPadding: EdgeInsets.zero,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        hintText: hint,
        hintStyle: AppTypography.brand(fontSize: 16, color: _muted),
      ),
    );
  }
}

/// Keeps a field's focus state so its border can follow it.
mixin _Focusable<T extends StatefulWidget> on State<T> {
  final focus = FocusNode();

  @override
  void initState() {
    super.initState();
    focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }
}

/// A pill text field with one thin border and a one-line error under it.
class PillField extends StatefulWidget {
  const PillField({
    super.key,
    required this.controller,
    required this.hint,
    this.validator,
    this.keyboardType,
    this.autofillHints,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.onSubmitted,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PillField> createState() => _PillFieldState();
}

class _PillFieldState extends State<PillField> with _Focusable {
  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      validator: (_) => widget.validator?.call(widget.controller.text),
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: _height,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            alignment: Alignment.centerLeft,
            decoration: _box(focused: focus.hasFocus, error: state.hasError),
            child: _Input(
              controller: widget.controller,
              focusNode: focus,
              hint: widget.hint,
              keyboardType: widget.keyboardType,
              autofillHints: widget.autofillHints,
              textInputAction: widget.textInputAction,
              textCapitalization: widget.textCapitalization,
              onSubmitted: widget.onSubmitted,
              onChanged: (v) {
                if (state.hasError) state.validate();
                widget.onChanged?.call(v);
              },
            ),
          ),
          _ErrorLine(state.errorText),
        ],
      ),
    );
  }
}

/// A password pill with its show/hide button beside it.
class PasswordPillField extends StatefulWidget {
  const PasswordPillField({
    super.key,
    required this.controller,
    required this.validator,
    required this.autofillHints,
    this.onSubmitted,
    this.hint = AuthCopy.password,
  });

  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final Iterable<String> autofillHints;
  final ValueChanged<String>? onSubmitted;

  /// What the empty field says. "Password" unless a form needs two.
  final String hint;

  @override
  State<PasswordPillField> createState() => _PasswordPillFieldState();
}

class _PasswordPillFieldState extends State<PasswordPillField> with _Focusable {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      validator: (_) => widget.validator(widget.controller.text),
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: _height,
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  alignment: Alignment.centerLeft,
                  decoration:
                      _box(focused: focus.hasFocus, error: state.hasError),
                  child: _Input(
                    controller: widget.controller,
                    focusNode: focus,
                    hint: widget.hint,
                    obscure: _hidden,
                    autofillHints: widget.autofillHints,
                    textInputAction: TextInputAction.done,
                    onSubmitted: widget.onSubmitted,
                    onChanged: (v) {
                      if (state.hasError) state.validate();
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: _hidden ? AuthCopy.showPassword : AuthCopy.hidePassword,
                child: Material(
                  color: _fill,
                  shape: const CircleBorder(side: BorderSide(color: _line)),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => setState(() => _hidden = !_hidden),
                    child: SizedBox.square(
                      dimension: _height,
                      child: Center(
                        child: AppIcon(
                          _hidden
                              ? HugeIcons.strokeRoundedView
                              : HugeIcons.strokeRoundedViewOff,
                          size: 22,
                          color: _muted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          _ErrorLine(state.errorText),
        ],
      ),
    );
  }
}

/// White pill with one thin border and Google's own logo.
class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key, required this.onPressed, this.busy = false});

  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: busy ? null : onPressed,
        style: OutlinedButton.styleFrom(
          shape: const StadiumBorder(),
          side: const BorderSide(color: _line),
          backgroundColor: Colors.white,
          foregroundColor: _ink,
          disabledForegroundColor: _ink,
        ),
        child: busy
            ? const _Spinner(color: AppColors.primary)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    'assets/images/brand/google.svg',
                    width: 22,
                    height: 22,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: OneLineText(
                      AuthCopy.google,
                      style: AppTypography.brand(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// The blue main button, with a spinner while it works.
class SubmitPill extends StatelessWidget {
  const SubmitPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      width: double.infinity,
      child: FilledButton(
        onPressed: busy ? () {} : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.primaryForeground,
          overlayColor: AppColors.primaryActive,
          shape: const StadiumBorder(),
        ),
        child: busy
            ? Semantics(
                label: 'Working',
                child: const _Spinner(color: Colors.white),
              )
            : OneLineText(
                label,
                alignment: Alignment.center,
                style: AppTypography.brand(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryForeground,
                ),
              ),
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 22,
      child: CircularProgressIndicator(strokeWidth: 2.4, color: color),
    );
  }
}

/// "or" between two thin lines.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    const line = Expanded(child: Divider(color: _line, thickness: 1));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          line,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              AuthCopy.or,
              style: AppTypography.brand(fontSize: 14, color: _muted),
            ),
          ),
          line,
        ],
      ),
    );
  }
}

/// A form-wide message on one line, read out by screen readers: red for a
/// problem, blue for good news ([info]).
class FormProblem extends StatelessWidget {
  const FormProblem({super.key, required this.message, this.info = false});

  final String message;
  final bool info;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        decoration: BoxDecoration(
          color: info ? const Color(0xFFEFF4FF) : const Color(0xFFFFF4F1),
          borderRadius: BorderRadius.circular(_height),
          border: Border.all(
            color: info ? const Color(0xFFB9CCF7) : _errorLine,
          ),
        ),
        child: OneLineText(
          message,
          alignment: Alignment.center,
          style: AppTypography.brand(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: info ? AppColors.primaryActive : _errorInk,
          ),
        ),
      ),
    );
  }
}

/// A one-line sentence with tappable links in it.
class LinkLine extends StatelessWidget {
  const LinkLine({super.key, required this.parts, this.fontSize = 14});

  /// (text, onTap). A null onTap is plain text.
  final List<(String, VoidCallback?)> parts;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final plain = AppTypography.brand(fontSize: fontSize, color: _muted);
    final link = AppTypography.brand(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      color: AppColors.primary,
    );
    return OneLineRichText(
      TextSpan(
        children: [
          for (final (text, onTap) in parts)
            TextSpan(
              text: text,
              style: onTap == null ? plain : link,
              recognizer: onTap == null
                  ? null
                  : (TapGestureRecognizer()..onTap = onTap),
            ),
        ],
      ),
    );
  }
}

/// A short centred paragraph under a screen's title.
class AuthLead extends StatelessWidget {
  const AuthLead(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTypography.brand(fontSize: 15, height: 1.5, color: _muted),
      ),
    );
  }
}
