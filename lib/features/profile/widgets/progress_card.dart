import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/one_line_text.dart';
import '../profile_copy.dart';

/// A sky card with the 3D trophy: level, XP bar and streak. Opens badges.
class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    required this.level,
    required this.progress,
    required this.xpToNext,
    required this.streak,
    required this.onTap,
  });

  final int level;

  /// 0 to 1 through the current level.
  final double progress;
  final int xpToNext;
  final int streak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const p = Pastels.sky;
    return Semantics(
      button: true,
      label: ProfileCopy.seeBadges,
      child: Material(
        color: p.fill,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OneLineText(
                        ProfileCopy.level(level),
                        style: AppTypography.brand(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.6,
                          color: Pastels.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          minHeight: 10,
                          backgroundColor: Colors.white,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      OneLineText(
                        ProfileCopy.xpToNext(xpToNext, level + 1),
                        style: AppTypography.brand(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: p.deep,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 32,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const AppIcon(
                              HugeIcons.strokeRoundedFire,
                              size: 16,
                              color: Color(0xFFF97316),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: OneLineText(
                                ProfileCopy.streak(streak),
                                style: AppTypography.brand(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Pastels.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Image.asset(
                  'assets/images/objects/trophy.webp',
                  width: 84,
                  excludeFromSemantics: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
