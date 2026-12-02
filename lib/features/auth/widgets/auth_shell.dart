import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/cloud_mascot.dart';

/// The log in and sign-up frame: a blue header with the cloud peeking over a
/// white card that scrolls up over it.
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    required this.title,
    required this.child,
    this.onBack,
    this.pose = CloudPose.wave,
  });

  final String title;
  final Widget child;
  final VoidCallback? onBack;
  final CloudPose pose;

  static const _headerHeight = 240.0;
  static const _overlap = 40.0;
  static const _radius = 36.0;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final screen = MediaQuery.sizeOf(context).height;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: top + _headerHeight,
              child: _Header(
                title: title,
                topInset: top,
                onBack: onBack,
                pose: pose,
              ),
            ),
            SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(top: top + _headerHeight - _overlap),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: screen - top - _headerHeight + _overlap,
                ),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(_radius)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      32,
                      24,
                      24 + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.topInset,
    required this.pose,
    this.onBack,
  });

  final String title;
  final double topInset;
  final CloudPose pose;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(child: HeaderPills(topInset: topInset)),
          Positioned(
            right: 18,
            bottom: 6,
            child: CloudMascot(
              pose: pose,
              float: const AlwaysStoppedAnimation(0),
              width: width * 0.3,
              grounded: true,
            ),
          ),
          Positioned(
            left: 24,
            right: width * 0.34,
            bottom: 64,
            child: Text(
              title,
              style: AppTypography.brand(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                letterSpacing: -1,
                height: 1.05,
                color: Colors.white,
              ),
            ),
          ),
          if (onBack != null)
            Positioned(
              left: 16,
              top: topInset + 8,
              child: _RoundButton(
                label: 'Back',
                icon: HugeIcons.strokeRoundedArrowLeft01,
                onTap: onBack!,
              ),
            ),
        ],
      ),
    );
  }
}

/// Three solid, tilted pills on the blue: the only decoration on the auth
/// screens (RULE.md UI-4). Fills its parent; sits near the top.
class HeaderPills extends StatelessWidget {
  const HeaderPills({super.key, required this.topInset});

  final double topInset;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Stack(
      children: [
        Positioned(
          right: width * 0.26,
          top: topInset + 18,
          child: _Pill(width: width * 0.34, color: const Color(0xFFFFD66B)),
        ),
        Positioned(
          right: -width * 0.08,
          top: topInset + 64,
          child: _Pill(width: width * 0.42, color: const Color(0xFF8EC9FF)),
        ),
        Positioned(
          left: -width * 0.1,
          top: topInset + 6,
          child: _Pill(width: width * 0.22, color: const Color(0xFF6EDBB0)),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.width, required this.color});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.42,
      child: Container(
        width: width,
        height: width * 0.38,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(width),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final List<List<dynamic>> icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.white.withValues(alpha: 0.18),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: AppIcon(icon, size: 22, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
