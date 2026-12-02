import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/cloud_mascot.dart';
import '../../../shared/widgets/one_line_text.dart';

/// The big lavender card (reference 2): what to do next, a Start pill, and
/// the thinking cloud standing on the card's floor.
class HeroCard extends StatefulWidget {
  const HeroCard({
    super.key,
    required this.title,
    required this.line,
    required this.button,
    required this.onTap,
  });

  final String title;
  final String line;
  final String button;
  final VoidCallback onTap;

  @override
  State<HeroCard> createState() => _HeroCardState();
}

class _HeroCardState extends State<HeroCard>
    with SingleTickerProviderStateMixin {
  late final _breath = AnimationController(
    duration: const Duration(milliseconds: 3000),
    vsync: this,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _breath.stop();
    } else if (!_breath.isAnimating) {
      _breath.repeat();
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const pastel = Pastels.lavender;
    return LayoutBuilder(
      builder: (context, box) {
        final mascot = (box.maxWidth * 0.34).clamp(100.0, 140.0);
        return Container(
          height: 176,
          decoration: BoxDecoration(
            color: pastel.fill,
            borderRadius: BorderRadius.circular(30),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                right: 10,
                bottom: 14,
                child: CloudMascot(
                  pose: CloudPose.think,
                  float: _breath,
                  width: mascot,
                  grounded: true,
                ),
              ),
              Positioned(
                left: 22,
                top: 22,
                right: mascot + 18,
                bottom: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OneLineText(
                      widget.title,
                      style: AppTypography.brand(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        color: Pastels.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.line,
                      maxLines: 2,
                      style: AppTypography.brand(
                        fontSize: 14,
                        height: 1.35,
                        color: pastel.deep,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      height: 46,
                      child: FilledButton(
                        onPressed: widget.onTap,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 26),
                        ),
                        child: OneLineText(
                          widget.button,
                          alignment: Alignment.center,
                          style: AppTypography.brand(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
