import 'package:flutter/material.dart';

import '../../../core/models/subject.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/one_line_text.dart';
import '../home_copy.dart';

/// Big pastel subject cards (reference 1), one per subject, colours in turn.
/// Home passes only the first few; "See all" covers the rest (MOBILE-9).
class SubjectCards extends StatelessWidget {
  const SubjectCards({
    super.key,
    required this.subjects,
    required this.bestScores,
    required this.onStart,
  });

  final List<Subject> subjects;

  /// Best score per subject code, when the student has sat it.
  final Map<String, int> bestScores;
  final ValueChanged<Subject> onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < subjects.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          SubjectCard(
            pastel: Pastels.at(i),
            code: subjects[i].code,
            title: subjects[i].displayTitle,
            badge: bestScores[subjects[i].code] == null
                ? HomeCopy.newSubject
                : HomeCopy.best(bestScores[subjects[i].code]!),
            badgeIcon: bestScores[subjects[i].code] == null
                ? null
                : HugeIcons.strokeRoundedAward01,
            footer: HomeCopy.questions(subjects[i].questionCount),
            onTap: () => onStart(subjects[i]),
          ),
        ],
      ],
    );
  }
}

/// One big pastel subject card: book icon, a white badge, code, title, a
/// muted footer line and the round arrow. Shared by Home, Practice and History.
class SubjectCard extends StatelessWidget {
  const SubjectCard({
    super.key,
    required this.pastel,
    required this.code,
    required this.title,
    required this.badge,
    this.badgeIcon,
    required this.footer,
    required this.onTap,
  });

  final Pastel pastel;
  final String code;

  /// The course name, when the catalogue has one.
  final String? title;
  final String badge;
  final List<List<dynamic>>? badgeIcon;
  final String footer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: pastel.fill,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: AppIcon(
                        HugeIcons.strokeRoundedBookOpen01,
                        size: 21,
                        color: pastel.deep,
                      ),
                    ),
                  ),
                  const Spacer(),
                  _Pill(icon: badgeIcon, text: badge),
                ],
              ),
              const SizedBox(height: 14),
              if (title != null) ...[
                OneLineText(
                  code,
                  style: AppTypography.brand(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: pastel.deep,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              OneLineText(
                title ?? code,
                style: AppTypography.brand(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Pastels.ink,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OneLineText(
                      footer,
                      style: AppTypography.brand(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Pastels.muted,
                      ),
                    ),
                  ),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: pastel.deep.withValues(alpha: 0.25)),
                    ),
                    child: const Center(
                      child: AppIcon(
                        HugeIcons.strokeRoundedArrowRight01,
                        size: 22,
                        strokeWidth: 2,
                        color: Pastels.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, this.icon});

  final String text;
  final List<List<dynamic>>? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppIcon(icon!, size: 15, color: Pastels.ink),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: AppTypography.brand(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Pastels.ink,
            ),
          ),
        ],
      ),
    );
  }
}
