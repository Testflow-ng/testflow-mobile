import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// A pick-one pill (Qruify chips): soft grey with a thin line, brand blue when
/// picked. Its label stays on one line (RULE.md MOBILE-1).
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary : Pastels.page,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.primary : const Color(0xFFDCE3EE),
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            height: 44,
            constraints: const BoxConstraints(minWidth: 56),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            // widthFactor 1: as wide as the text, never the whole row.
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: AppTypography.brand(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : Pastels.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A small muted label above a row of [ChoicePill]s.
class ChoiceLabel extends StatelessWidget {
  const ChoiceLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: AppTypography.brand(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: Pastels.muted,
        ),
      ),
    );
  }
}
