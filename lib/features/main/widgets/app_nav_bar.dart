import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';

class AppNavDestination {
  /// A Hugeicons icon (RULE.md UI-2).
  final List<List<dynamic>> icon;
  final String label;

  const AppNavDestination({required this.icon, required this.label});
}

/// The floating tab bar: three destinations in a pill, the account on its own.
///
/// ## Why it is split in two
///
/// Home, Practice and History are the app — three views of the same work, and
/// grouping them says so. The account is not the app; it is where you go to
/// change something about yourself and come back. Giving it its own button
/// makes that difference visible before the student taps anything, and it puts
/// the one destination nobody needs mid-session at the far edge of the reach
/// zone, where a right thumb has to travel for it.
///
/// ## Motion
///
/// Tabs get pressed dozens of times a session, which caps the motion budget at
/// *near-imperceptible*. So: a 180ms slide of the indicator (state indication —
/// it shows which of three slots you moved to), a 90ms press response, and
/// nothing else. No bounce, no spring, no icon that spins. All of it drops to
/// an instant swap under reduced motion.
///
/// ## Both platforms
///
/// One bar, deliberately, rather than a Material bar on Android and a tab bar
/// on iOS: three fixed destinations in a bottom bar is the convention on both.
/// What actually differs between them is the inset at the bottom — a gesture
/// pill on iOS, a gesture bar or three buttons on Android — and [SafeArea]
/// handles that, which is the part a hardcoded 34pt would get wrong.
class AppNavBar extends StatelessWidget {
  final List<AppNavDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  const AppNavBar({
    super.key,
    required this.destinations,
    required this.currentIndex,
    required this.onSelected,
  });

  /// Everything after the last group is the account.
  static const _groupSize = 3;

  static const _barHeight = 62.0;

  static const _chromeHeight = _barHeight + AppDimens.space2 + 8;

  /// What a scrolling screen inside the shell must add to its bottom padding
  /// so its last row clears the floating bar.
  ///
  /// The shell extends the body behind the bar — that is what "floating"
  /// means — so nothing reserves the space any more and every scroll view has
  /// to. Read it here rather than from `MediaQuery.padding`: [Scaffold]
  /// *removes* bottom padding from the MediaQuery it gives its body, so a
  /// reservation passed that way is stripped before the list ever sees it,
  /// which is exactly how content ended up hidden behind the bar.
  ///
  /// `viewPadding` rather than `padding` for the gesture inset, because that
  /// one survives the same trip.
  static double reservedFor(BuildContext context) =>
      _chromeHeight + MediaQuery.viewPaddingOf(context).bottom;

  @override
  Widget build(BuildContext context) {
    final grouped = destinations.take(_groupSize).toList();
    final account =
        destinations.length > _groupSize ? destinations[_groupSize] : null;

    void select(int index) {
      if (index == currentIndex) return;
      HapticFeedback.selectionClick();
      onSelected(index);
    }

    return SafeArea(
      top: false,
      child: Padding(
        // 8 at the bottom, not 12: below this sits the home indicator's own
        // inset, and the two stacked left the bar sitting visibly high off the
        // bottom edge.
        padding: const EdgeInsets.fromLTRB(
          AppDimens.space4,
          AppDimens.space2,
          AppDimens.space4,
          8,
        ),
        child: Row(
          children: [
            Expanded(
              child: _Pill(
                height: _barHeight,
                child: _GroupedTabs(
                  destinations: grouped,
                  currentIndex: currentIndex,
                  onSelected: select,
                ),
              ),
            ),
            if (account != null) ...[
              const SizedBox(width: AppDimens.space3),
              _AccountButton(
                destination: account,
                size: _barHeight,
                isActive: currentIndex == _groupSize,
                onTap: () => select(_groupSize),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The shared surface for both halves: same colour, same radius, same shadow,
/// so the pill and the circle read as two pieces of one bar rather than two
/// components that happen to be adjacent.
class _Pill extends StatelessWidget {
  final Widget child;
  final double height;
  final double? width;

  const _Pill({required this.child, required this.height, this.width});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceStrongDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(
          color: (isDark ? Colors.white : AppColors.gray900).withOpacity(
            isDark ? 0.07 : 0.05,
          ),
        ),
        // Lifted, not stuck to the page: a floating bar with no shadow is a
        // pill-shaped hole. Kept soft and low so it does not read as a modal.
        boxShadow: [
          BoxShadow(
            color: AppColors.gray900.withOpacity(isDark ? 0.35 : 0.10),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: AppColors.gray900.withOpacity(isDark ? 0.25 : 0.04),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _GroupedTabs extends StatelessWidget {
  final List<AppNavDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  const _GroupedTabs({
    required this.destinations,
    required this.currentIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final count = destinations.length;
    // Clamped so the indicator parks under the first tab while the account is
    // selected, instead of sliding off the end of the pill.
    final active = currentIndex.clamp(0, count - 1);

    return Stack(
      children: [
        // The indicator slides between slots. Alignment rather than a
        // Positioned left offset: it is resolution-independent, so it lands
        // exactly on the slot at any pill width.
        AnimatedAlign(
          alignment: Alignment(
            count == 1 ? 0 : (active / (count - 1)) * 2 - 1,
            0,
          ),
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            // Fades out entirely when the account tab is up, so the pill does
            // not claim a selection it does not have.
            opacity: currentIndex < count ? 1 : 0,
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 140),
            // heightFactor is not optional here: a DecoratedBox with no child
            // has no intrinsic size, so without it the indicator renders one
            // slot wide and zero pixels tall — invisible.
            child: FractionallySizedBox(
              widthFactor: 1 / count,
              heightFactor: 1,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
              ),
            ),
          ),
        ),
        Row(
          children: [
            for (var i = 0; i < count; i++)
              Expanded(
                child: _Tab(
                  destination: destinations[i],
                  isActive: i == currentIndex,
                  onTap: () => onSelected(i),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Tab extends StatefulWidget {
  final AppNavDestination destination;
  final bool isActive;
  final VoidCallback onTap;

  const _Tab({
    required this.destination,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = widget.isActive ? Colors.white : Pastels.muted;

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      behavior: HitTestBehavior.opaque,
      child: _Press(
        pressed: _pressed,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(
              widget.destination.icon,
              size: 22,
              strokeWidth: widget.isActive ? 2 : 1.8,
              color: color,
            ),
            const SizedBox(height: 3),
            // Labels stay. Icon-only navigation tests badly for everyone and
            // worse for a first-time user deciding what "Practice" even is
            // here — the two pixels it costs are not worth the ambiguity.
            Text(
              widget.destination.label,
              style: AppTypography.brand(
                fontSize: 10,
                fontWeight: widget.isActive ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: 0.1,
                height: 1,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountButton extends StatefulWidget {
  final AppNavDestination destination;
  final double size;
  final bool isActive;
  final VoidCallback onTap;

  const _AccountButton({
    required this.destination,
    required this.size,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_AccountButton> createState() => _AccountButtonState();
}

class _AccountButtonState extends State<_AccountButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      selected: widget.isActive,
      label: widget.destination.label,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        behavior: HitTestBehavior.opaque,
        child: _Press(
          pressed: _pressed,
          child: _Pill(
            height: widget.size,
            width: widget.size,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                width: widget.size - 12,
                height: widget.size - 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  // Solid when selected, not a tint: this button has no label
                  // to carry the state, so the fill has to do all of it.
                  color:
                      widget.isActive ? AppColors.primary : Colors.transparent,
                ),
                child: Center(
                  child: AppIcon(
                    widget.destination.icon,
                    size: 23,
                    strokeWidth: widget.isActive ? 2 : 1.8,
                    color: widget.isActive ? Colors.white : Pastels.muted,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The press response, shared so both halves answer a thumb identically.
///
/// 90ms: a tap has to be acknowledged inside the window where the finger is
/// still down, or the control feels dead. There is no hover on a phone, so this
/// is the only feedback that exists before the screen changes.
class _Press extends StatelessWidget {
  final bool pressed;
  final Widget child;

  const _Press({required this.pressed, required this.child});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedScale(
      scale: pressed && !reduceMotion ? 0.93 : 1,
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      child: child,
    );
  }
}
