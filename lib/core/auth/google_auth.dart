import 'package:google_sign_in/google_sign_in.dart';

import '../api/api_config.dart';

/// Thrown when Google's sheet could not give us a token for a reason other
/// than the student closing it.
class GoogleAuthFailure implements Exception {
  const GoogleAuthFailure();
}

/// The phone's own Google account sheet.
class GoogleAuth {
  GoogleAuth._();

  static Future<void>? _ready;

  static Future<void> _init() => _ready ??= GoogleSignIn.instance.initialize(
        serverClientId: ApiConfig.googleServerClientId,
      );

  /// The ID token for the account the student picked, or null if they closed
  /// the sheet.
  static Future<String?> idToken() async {
    await _init();
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      throw const GoogleAuthFailure();
    }
    final token = account.authentication.idToken;
    if (token == null) throw const GoogleAuthFailure();
    return token;
  }

  /// Forget the picked account, so the next sign-in shows the picker again.
  static Future<void> signOut() async {
    try {
      await _init();
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Not signed in with Google, or no Google services: nothing to forget.
    }
  }
}
