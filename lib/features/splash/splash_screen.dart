import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_providers.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/router/app_router.dart';
import '../../shared/widgets/cloud_mascot.dart';
import 'widgets/splash_scene.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const _minimumShow = Duration(milliseconds: 1600);
  static const _slowAfter = Duration(milliseconds: 2500);

  Timer? _slowTimer;
  bool _slow = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _start();
  }

  Future<void> _start() async {
    await Future.wait([
      precacheImage(const AssetImage(SplashScene.skyAsset), context),
      precacheImage(AssetImage(CloudPose.wave.asset), context),
    ]);
    if (!mounted) return;

    _slowTimer = Timer(_slowAfter, () {
      if (mounted) setState(() => _slow = true);
    });

    // Touching a provider's notifier while the tree builds throws.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;

    await Future.wait<void>([
      ref.read(authProvider.notifier).bootstrap(),
      Future<void>.delayed(_minimumShow),
    ]);
    _navigate();
  }

  void _navigate() {
    if (!mounted) return;
    final onboardingDone = ref.read(onboardingProvider);
    final authState = ref.read(authProvider);

    if (!onboardingDone) {
      context.go(AppRoutes.onboarding);
    } else if (authState.isAuthenticated && authState.needsUsername) {
      context.go(AppRoutes.usernameSetup);
    } else if (authState.isAuthenticated) {
      context.go(AppRoutes.home);
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SplashScene(showLoading: _slow);
}
