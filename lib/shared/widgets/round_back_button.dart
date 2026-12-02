import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import 'app_icon.dart';

/// The round white back button at the top of pushed pages.
class RoundBackButton extends StatelessWidget {
  const RoundBackButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Back',
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(side: BorderSide(color: Color(0xFFE6E9F0))),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const SizedBox.square(
            dimension: 44,
            child: Center(
              child: AppIcon(
                HugeIcons.strokeRoundedArrowLeft01,
                size: 22,
                color: Pastels.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
