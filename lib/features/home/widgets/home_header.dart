import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/one_line_text.dart';
import '../home_copy.dart';

/// Avatar, greeting, level bar, and the streak button (references 1 and 2).
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.firstName,
    this.avatarUrl,
    required this.level,
    required this.levelProgress,
    required this.streak,
    required this.onStreak,
  });

  final String firstName;
  final String? avatarUrl;
  final int level;
  final double levelProgress;
  final int streak;
  final VoidCallback onStreak;

  @override
  Widget build(BuildContext context) {
    final initial = firstName.isEmpty ? '?' : firstName[0].toUpperCase();
    return Row(
      children: [
        _Avatar(url: avatarUrl, initial: initial),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OneLineText(
                HomeCopy.greeting(firstName),
                style: AppTypography.brand(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Pastels.ink,
                ),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: levelProgress,
                        minHeight: 7,
                        backgroundColor: const Color(0xFFE6E9F0),
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    HomeCopy.level(level),
                    style: AppTypography.brand(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Pastels.muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Semantics(
          button: true,
          label: HomeCopy.streak(streak),
          child: Material(
            color: Colors.white,
            shape: const StadiumBorder(
              side: BorderSide(color: Color(0xFFE6E9F0)),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onStreak,
              child: SizedBox(
                height: 48,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppIcon(
                        HugeIcons.strokeRoundedFire,
                        size: 20,
                        color: Color(0xFFFF7A1A),
                      ),
                      const SizedBox(width: 6),
                      ExcludeSemantics(
                        child: Text(
                          '$streak',
                          style: AppTypography.brand(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Pastels.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The student's photo from the backend, or their initial when there is none
/// or it can't load (offline).
class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.initial});

  final String? url;
  final String initial;

  @override
  Widget build(BuildContext context) {
    final letter = Center(
      child: Text(
        initial,
        style: AppTypography.brand(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: Pastels.lavender.deep,
        ),
      ),
    );
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Pastels.lavender.fill,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
      ),
      clipBehavior: Clip.antiAlias,
      child: url == null
          ? letter
          : Image.network(
              url!,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => letter,
              loadingBuilder: (_, child, progress) =>
                  progress == null ? child : letter,
            ),
    );
  }
}
