import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/cloud_mascot.dart';
import '../history/widgets/history_parts.dart';

/// A link that leads nowhere in this version of the app: a stale deep link,
/// a share from an older build, a typo.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Pastels.page,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: HistoryMessage(
              pose: CloudPose.think,
              text: "This page isn't here.",
              line: 'The link may be from an older version.',
              button: 'Back to home',
              onTap: () => context.go(AppRoutes.home),
            ),
          ),
        ),
      ),
    );
  }
}
