import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../shared/widgets/widgets.dart';

/// A route that does not exist — a stale deep link, a share from an older
/// build, a typo. Flo is confused, which is the honest reading: the app does
/// not know what this is either.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: FloMessage(
              state: FloState.confused,
              title: 'This page has moved on',
              body:
                  'The link you followed does not lead anywhere in this version of the app.',
              action: AppButton(
                label: 'Back to Home',
                onPressed: () => context.go(AppRoutes.home),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
