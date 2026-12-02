import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/app_providers.dart';
import '../../core/router/app_router.dart';
import 'onboarding_pages.dart';
import 'widgets/onboarding_art.dart';
import 'widgets/onboarding_card.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OnboardingView(
      onFinish: () {
        ref.read(onboardingProvider.notifier).complete();
        context.go(AppRoutes.register);
      },
    );
  }
}

/// The swipeable pages. Holds no app state, so it can be rendered on its own.
class OnboardingView extends StatefulWidget {
  const OnboardingView(
      {super.key, required this.onFinish, this.initialPage = 0});

  final VoidCallback onFinish;
  final int initialPage;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView>
    with TickerProviderStateMixin {
  late final _controller = PageController(initialPage: widget.initialPage);
  late int _page = widget.initialPage;

  late final _float = AnimationController(
    duration: const Duration(milliseconds: 3000),
    vsync: this,
  );
  late final _twinkle = AnimationController(
    duration: const Duration(milliseconds: 4000),
    vsync: this,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _float.stop();
      _twinkle.stop();
    } else {
      if (!_float.isAnimating) _float.repeat();
      if (!_twinkle.isAnimating) _twinkle.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _float.dispose();
    _twinkle.dispose();
    super.dispose();
  }

  void _next() {
    HapticFeedback.selectionClick();
    _controller.nextPage(
      duration: MediaQuery.disableAnimationsOf(context)
          ? const Duration(milliseconds: 1)
          : const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  /// Background and shelf blend between pages as the swipe moves.
  (Color, Color) _colours() {
    final position =
        _controller.hasClients && _controller.position.hasContentDimensions
            ? _controller.page ?? _page.toDouble()
            : _page.toDouble();
    final i = position.floor().clamp(0, onboardingPages.length - 1);
    final j = (i + 1).clamp(0, onboardingPages.length - 1);
    final t = position - i;
    final a = onboardingPages[i];
    final b = onboardingPages[j];
    return (
      Color.lerp(a.background, b.background, t)!,
      Color.lerp(a.shelf, b.shelf, t)!,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final (background, shelf) = _colours();
          return Scaffold(
            backgroundColor: background,
            body: Column(
              children: [
                Expanded(
                  child: OnboardingArt(
                    controller: _controller,
                    shelf: shelf,
                    float: _float,
                    twinkle: _twinkle,
                    onPageChanged: (index) => setState(() => _page = index),
                  ),
                ),
                OnboardingCard(
                  pageIndex: _page,
                  shelf: shelf,
                  onNext: _next,
                  onFinish: widget.onFinish,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
