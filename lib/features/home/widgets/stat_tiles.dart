import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/one_line_text.dart';
import '../home_copy.dart';

/// Two coloured number tiles (reference 1, "Lessons 60 / Hours 32").
class StatTiles extends StatelessWidget {
  const StatTiles({
    super.key,
    required this.examsTaken,
    required this.averageScore,
    required this.onOpen,
  });

  final int examsTaken;
  final int averageScore;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatTile(
            pastel: Pastels.mint,
            object: 'assets/images/objects/books.webp',
            label: HomeCopy.examsTaken,
            value: '$examsTaken',
            onOpen: onOpen,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatTile(
            pastel: Pastels.butter,
            object: 'assets/images/objects/clock.webp',
            label: HomeCopy.averageScore,
            value: '$averageScore%',
            onOpen: onOpen,
          ),
        ),
      ],
    );
  }
}

/// One coloured number tile with a 3D object in the corner. The round
/// arrow shows only when there's somewhere to go ([onOpen]).
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.pastel,
    required this.object,
    required this.label,
    required this.value,
    this.onOpen,
  });

  final Pastel pastel;
  final String object;
  final String label;
  final String value;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: pastel.fill,
        borderRadius: BorderRadius.circular(26),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: 12,
            top: 12,
            child: Image.asset(object, width: 46, excludeFromSemantics: true),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 52),
                  child: OneLineText(
                    label,
                    style: AppTypography.brand(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: pastel.deep,
                    ),
                  ),
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: OneLineText(
                        value,
                        style: AppTypography.brand(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1,
                          color: Pastels.ink,
                        ),
                      ),
                    ),
                    if (onOpen != null)
                      _RoundArrow(label: HomeCopy.openHistory, onTap: onOpen!),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundArrow extends StatelessWidget {
  const _RoundArrow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const SizedBox.square(
            dimension: 44,
            child: Center(
              child: AppIcon(
                HugeIcons.strokeRoundedArrowUpRight01,
                size: 20,
                strokeWidth: 2,
                color: Pastels.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
