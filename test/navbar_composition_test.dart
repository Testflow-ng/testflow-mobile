import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/theme/theme.dart';
import 'package:testflow/features/main/widgets/app_nav_bar.dart';
import 'package:testflow/shared/widgets/app_icon.dart';

const _destinations = [
  AppNavDestination(icon: HugeIcons.strokeRoundedHome01, label: 'Home'),
  AppNavDestination(icon: HugeIcons.strokeRoundedNoteEdit, label: 'Practice'),
  AppNavDestination(icon: HugeIcons.strokeRoundedClock01, label: 'History'),
  AppNavDestination(icon: HugeIcons.strokeRoundedUser, label: 'Profile'),
];

/// Opt-in. These capture PNGs through `RepaintBoundary.toImage`, which leaves
/// the test isolate hanging at teardown on some machines and turned a
/// one-second suite into a ten-minute timeout. They are a design aid, not a
/// regression test — nothing here asserts. Run them deliberately:
///
///     RENDER_GOLDENS=1 flutter test test/<file>
final _enabled = Platform.environment['RENDER_GOLDENS'] != null;

void main() {
  testWidgets('floating nav bar, light and dark, at two tab positions',
      (tester) async {
    const size = Size(393, 300);
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: key,
          child: Column(
            children: [
              // Light theme, Home selected.
              Expanded(
                child: Theme(
                  data: AppTheme.light(),
                  child: Scaffold(
                    body: const SizedBox.expand(),
                    bottomNavigationBar: AppNavBar(
                      destinations: _destinations,
                      currentIndex: 0,
                      onSelected: (_) {},
                    ),
                  ),
                ),
              ),
              // Dark theme, Profile selected.
              Expanded(
                child: Theme(
                  data: AppTheme.dark(),
                  child: Scaffold(
                    backgroundColor: AppColors.backgroundDark,
                    body: const SizedBox.expand(),
                    bottomNavigationBar: AppNavBar(
                      destinations: _destinations,
                      currentIndex: 3,
                      onSelected: (_) {},
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/nav').createSync(recursive: true);
    File('build/nav/navbar.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  }, skip: !_enabled);
}
