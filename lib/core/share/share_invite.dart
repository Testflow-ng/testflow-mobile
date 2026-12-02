import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models/user.dart';

/// Where the app can be got. Update these when the listings go live.
class AppLinks {
  AppLinks._();

  static const androidId = 'com.testflow.ferousco';

  /// Set once App Store Connect issues one.
  static const appleId = String.fromEnvironment('APPLE_APP_ID');

  static const website = 'https://testflow.app';

  static const supportEmail = 'mailto:feranmioresajo@gmail.com';
  static const privacy =
      'https://ferousco-dev.github.io/testflow-policy/privacy.html';
  static const terms =
      'https://ferousco-dev.github.io/testflow-policy/terms.html';

  static const playStore =
      'https://play.google.com/store/apps/details?id=$androidId';

  static String get appStore =>
      appleId.isEmpty ? website : 'https://apps.apple.com/app/id$appleId';

  /// The link to put in an invite.
  ///
  /// The store link for the platform the sender is on, because the person they
  /// are sending it to is most likely on the same one — and the website
  /// otherwise, which lists both. Never a bare store link on a platform whose
  /// listing does not exist yet: a dead App Store URL is worse than the site.
  static String get invite {
    if (Platform.isAndroid) return playStore;
    if (Platform.isIOS && appleId.isNotEmpty) return appStore;
    return website;
  }
}

/// The invite message, in the sender's own voice.
///
/// Written first person and signed with their handle, because that is what
/// makes it an invitation rather than an advert — the friend receiving it
/// should see a person they know, not a marketing line.
String inviteMessage(User user) {
  final name = user.username?.trim().isNotEmpty == true
      ? '@${user.username}'
      : user.firstName;
  return "Hi, I'm $name. Join me on TestFlow and let's practise for exams "
      'together.\n\n${AppLinks.invite}';
}

/// Opens the system share sheet.
///
/// [origin] is required on iPad, where a share sheet is a popover that has to
/// point at whatever was tapped; without it the call throws there. Pass the
/// button's rect.
Future<void> shareInvite(
  BuildContext context,
  User user, {
  Rect? origin,
}) async {
  await SharePlus.instance.share(
    ShareParams(
      text: inviteMessage(user),
      subject: 'Join me on TestFlow',
      sharePositionOrigin: origin,
    ),
  );
}
