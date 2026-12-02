import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import 'app_icon.dart';
import 'one_line_text.dart';

/// One option in a [DropdownPill]: what it stands for and what it says.
class DropdownOption {
  const DropdownOption(this.value, this.label);

  final String value;
  final String label;
}

/// A pill showing the current choice and a down arrow; tapping it drops a
/// rounded menu with a tick on the picked option. The menu scrolls when the
/// list is long (RULE.md MOBILE-9). The arrow turns up while the menu is open.
class DropdownPill extends StatefulWidget {
  const DropdownPill({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.semanticLabel,
    this.height = 56,
  });

  final List<DropdownOption> options;
  final String selected;
  final ValueChanged<String> onSelected;
  final String semanticLabel;
  final double height;

  @override
  State<DropdownPill> createState() => _DropdownPillState();
}

class _DropdownPillState extends State<DropdownPill> {
  bool _open = false;

  void _setOpen(bool open) {
    if (mounted && open != _open) setState(() => _open = open);
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.options;
    final selected = widget.selected;
    final height = widget.height;
    final current = options.firstWhere(
      (o) => o.value == selected,
      orElse: () => options.first,
    );
    return Semantics(
      button: true,
      label: '${widget.semanticLabel}, ${current.label}',
      excludeSemantics: true,
      // No grey press block on the items: it filled square to the menu's
      // edges. The tick and the blue label already show the pick.
      child: Theme(
        data: Theme.of(context).copyWith(
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
        ),
        child: PopupMenuButton<String>(
          // No initialValue: the tick marks the pick, so the item doesn't also
          // need a grey block that ignored the menu's rounded corners.
          onOpened: () => _setOpen(true),
          onCanceled: () => _setOpen(false),
          onSelected: (v) {
            _setOpen(false);
            widget.onSelected(v);
          },
          clipBehavior: Clip.antiAlias,
          menuPadding: const EdgeInsets.symmetric(vertical: 6),
          position: PopupMenuPosition.under,
          offset: const Offset(0, 6),
          color: Colors.white,
          elevation: 6,
          shadowColor: const Color(0x29061633),
          surfaceTintColor: Colors.transparent,
          constraints: const BoxConstraints(minWidth: 180, maxHeight: 360),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFE6E9F0)),
          ),
          itemBuilder: (context) => [
            for (final o in options)
              PopupMenuItem<String>(
                value: o.value,
                height: 48,
                child: Row(
                  children: [
                    Expanded(
                      child: OneLineText(
                        o.label,
                        style: AppTypography.brand(
                          fontSize: 15,
                          fontWeight: o.value == selected
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: o.value == selected
                              ? AppColors.primary
                              : Pastels.ink,
                        ),
                      ),
                    ),
                    if (o.value == selected)
                      const AppIcon(
                        HugeIcons.strokeRoundedTick02,
                        size: 18,
                        strokeWidth: 2.2,
                        color: AppColors.primary,
                      ),
                  ],
                ),
              ),
          ],
          child: Container(
            height: height,
            padding: const EdgeInsets.only(left: 18, right: 14),
            decoration: BoxDecoration(
              color: Pastels.page,
              borderRadius: BorderRadius.circular(height),
              border: Border.all(color: const Color(0xFFDCE3EE)),
            ),
            child: Row(
              children: [
                // The label takes the room, so the arrow sits at the far right.
                Expanded(
                  child: OneLineText(
                    current.label,
                    style: AppTypography.brand(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Pastels.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: const AppIcon(
                    HugeIcons.strokeRoundedArrowDown01,
                    size: 18,
                    strokeWidth: 2,
                    color: Pastels.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
