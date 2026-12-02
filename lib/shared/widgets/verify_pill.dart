import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import 'app_icon.dart';
import 'one_line_text.dart';

const _text = 'Confirm your email to take graded exams.';

/// The slim butter reminder shown until the student confirms their email.
class VerifyPill extends StatelessWidget {
  const VerifyPill({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Pastels.butter.fill,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              AppIcon(
                HugeIcons.strokeRoundedMail01,
                size: 20,
                color: Pastels.butter.deep,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OneLineText(
                  _text,
                  style: AppTypography.brand(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Pastels.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const AppIcon(
                HugeIcons.strokeRoundedArrowRight01,
                size: 18,
                color: Pastels.ink,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
