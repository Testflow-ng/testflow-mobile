import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A titled group of settings rows: heading outside, rows inside one card.
///
/// The heading is the display face at full contrast, not a muted uppercase
/// overline. On a settings screen the headings are the map — they are how you
/// find "the notification one" without reading eleven rows — and a 12px grey
/// overline is the one piece of type on the screen you cannot skim.
class SettingsGroup extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const SettingsGroup({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(const SettingsDivider());
      rows.add(children[i]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppDimens.space1,
            bottom: AppDimens.space3,
          ),
          child: Text(title, style: theme.textTheme.headlineSmall),
        ),
        AppCardShell(child: Column(children: rows)),
      ],
    );
  }
}

/// The card the rows sit in. Separate from `AppCard` because these rows need
/// their own ink and clipping, and because a settings card carries no padding.
class AppCardShell extends StatelessWidget {
  final Widget child;

  const AppCardShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppDimens.radiusCard);

    final card = Material(
      color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: child,
    );

    if (isDark) return card;
    return DecoratedBox(
      decoration:
          BoxDecoration(borderRadius: radius, boxShadow: AppShadows.card),
      child: card,
    );
  }
}

class SettingsDivider extends StatelessWidget {
  const SettingsDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Divider(
      height: 1,
      thickness: 1,
      // Indented to the label, so the divider separates rows without cutting
      // the icon column into segments.
      indent: AppDimens.space4 + 26 + AppDimens.space3,
      endIndent: 0,
      color: (isDark ? Colors.white : AppColors.gray900).withOpacity(0.06),
    );
  }
}

/// One settings row: icon, label, optional value, chevron.
///
/// The icons are one weight in one colour, not eight tinted tiles. A column of
/// coloured squares down a settings screen looks busy and, worse, it is
/// meaningless — nothing is learned from "privacy is green". Colour is kept for
/// the one row where it carries a warning, and for sign out.
class SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final Color? tint;
  final Widget? trailing;
  final VoidCallback? onTap;

  const SettingsRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.tint,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = tint ?? theme.colorScheme.onSurface.withOpacity(0.62);

    return InkWell(
      onTap: onTap,
      child: Padding(
        // 15 vertical on a 26pt icon puts the row at 56 — comfortably over the
        // 48dp minimum without the airy list feeling of a 64pt row.
        padding: const EdgeInsets.fromLTRB(
          AppDimens.space4,
          15,
          AppDimens.space4,
          15,
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: ink),
            const SizedBox(width: AppDimens.space3 + 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.titleMedium?.copyWith(color: tint),
                  ),
                  if (value != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      value!,
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              Icon(
                AppIcons.next,
                size: 18,
                color: theme.colorScheme.onSurface.withOpacity(0.3),
              ),
          ],
        ),
      ),
    );
  }
}

/// A settings row whose trailing control is a switch.
///
/// The whole row toggles, not only the switch: a 52x32 target at the far right
/// edge of a 6-inch phone is the worst-placed control on the screen for a
/// right thumb.
class SettingsSwitchRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final bool switchValue;
  final ValueChanged<bool> onChanged;

  const SettingsSwitchRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    required this.switchValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SettingsRow(
      icon: icon,
      label: label,
      value: value,
      onTap: () => onChanged(!switchValue),
      trailing: IgnorePointer(
        child: Switch(value: switchValue, onChanged: onChanged),
      ),
    );
  }
}
