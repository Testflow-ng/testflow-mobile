import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/one_line_text.dart';

/// One white rounded card of rows with thin dividers between them.
class ProfileList extends StatelessWidget {
  const ProfileList({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE6E9F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                thickness: 1,
                indent: 72,
                color: Color(0xFFEEF1F6),
              ),
            rows[i],
          ],
        ],
      ),
    );
  }
}

/// A row: a pastel icon circle, a label with an optional muted line, and an
/// arrow, a switch or a small count on the right.
class ProfileRow extends StatelessWidget {
  const ProfileRow({
    super.key,
    required this.icon,
    required this.pastel,
    required this.label,
    this.line,
    this.onTap,
    this.switchValue,
    this.onSwitch,
    this.badge,
  });

  final List<List<dynamic>> icon;
  final Pastel pastel;
  final String label;
  final String? line;
  final VoidCallback? onTap;

  /// When set, the row shows a switch instead of an arrow.
  final bool? switchValue;
  final ValueChanged<bool>? onSwitch;

  /// A small blue count before the arrow, such as exams waiting to upload.
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final toggle = switchValue;
    return InkWell(
      onTap: toggle == null ? onTap : () => onSwitch?.call(!toggle),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 68),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: pastel.fill,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: AppIcon(icon, size: 20, color: pastel.deep),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OneLineText(
                      label,
                      style: AppTypography.brand(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Pastels.ink,
                      ),
                    ),
                    if (line != null) ...[
                      const SizedBox(height: 2),
                      OneLineText(
                        line!,
                        style: AppTypography.brand(
                          fontSize: 13,
                          color: Pastels.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (toggle != null)
                Switch.adaptive(
                  value: toggle,
                  activeTrackColor: AppColors.primary,
                  onChanged: onSwitch,
                )
              else ...[
                if (badge != null && badge! > 0) ...[
                  Container(
                    height: 24,
                    constraints: const BoxConstraints(minWidth: 24),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      '$badge',
                      style: AppTypography.brand(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                const AppIcon(
                  HugeIcons.strokeRoundedArrowRight01,
                  size: 20,
                  color: Pastels.muted,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
