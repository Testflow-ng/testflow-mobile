import 'package:flutter/material.dart';

import '../../shared/widgets/cloud_mascot.dart';

class OnboardingPageData {
  const OnboardingPageData({
    required this.pose,
    required this.object,
    required this.title,
    required this.body,
    required this.background,
    required this.shelf,
  });

  final CloudPose pose;
  final String object;
  final String title;
  final String body;
  final Color background;
  final Color shelf;
}

const onboardingPages = [
  OnboardingPageData(
    pose: CloudPose.think,
    object: 'assets/images/objects/clock.webp',
    title: 'Feels like\nthe real exam',
    body:
        'Answer real past questions against the clock and see your score as soon as you finish.',
    background: Color(0xFFD6ECFF),
    shelf: Color(0xFFB4DAFF),
  ),
  OnboardingPageData(
    pose: CloudPose.wave,
    object: 'assets/images/objects/books.webp',
    title: 'Study wherever\nyou are',
    body:
        'Download a subject once and keep practising when your data runs out.',
    background: Color(0xFFE6DDF8),
    shelf: Color(0xFFCDBDF0),
  ),
  OnboardingPageData(
    pose: CloudPose.celebrate,
    object: 'assets/images/objects/trophy.webp',
    title: 'Watch yourself\nget better',
    body:
        'TestFlow shows the topics you miss most, so you know what to practise next. It\'s free.',
    background: Color(0xFFFFF1C7),
    shelf: Color(0xFFFBE08F),
  ),
];
