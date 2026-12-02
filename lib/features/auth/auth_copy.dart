import '../../core/api/api_exception.dart';
import '../../core/auth/google_auth.dart';

/// Every word the log in and sign-up screens show, in one place.
class AuthCopy {
  AuthCopy._();

  static const signUpTitle = 'Create your\naccount';
  static const logInTitle = 'Welcome\nback';
  static const google = 'Continue with Google';
  static const or = 'or';
  static const fullName = 'Full name';
  static const email = 'Email';
  static const password = 'Password';
  static const showPassword = 'Show password';
  static const hidePassword = 'Hide password';
  static const createAccount = 'Create account';
  static const logIn = 'Log in';
  static const forgotPassword = 'Forgot password?';
  static const termsLead = 'By signing up, you agree to our ';
  static const terms = 'Terms';
  static const termsAnd = ' and ';
  static const privacy = 'Privacy Policy';
  static const haveAccount = 'Have an account? ';
  static const newHere = 'New here? ';
  static const createOne = 'Create an account';

  static const usernameTitle = 'Pick a\nusername';
  static const usernameLead = 'Other students see it on the leaderboard.';
  static const username = 'Username';
  static const continueLabel = 'Continue';

  static const forgotTitle = 'Reset your\npassword';
  static const forgotLead =
      "Enter your email and we'll send you a link to set a new password.";
  static const sendResetLink = 'Send reset link';
  static const remembered = 'Remembered it? ';

  static const sentTitle = 'Check your\nemail';
  static String sentLead(String email) =>
      'If an account uses $email, a reset link is on its way.';
  static const backToLogIn = 'Back to log in';
  static const didntGetIt = "Didn't get it? ";
  static const sendAgain = 'Send again';

  static const verifyTitle = 'Confirm your\nemail';
  static String verifyLead(String email) =>
      'We sent a link to $email. Tap it, then come back here. '
      'You need this to take graded exams.';
  static const confirmed = "I've confirmed it";
  static const sendLinkAgain = 'Send the link again';
  static const skipForNow = 'Skip for now';
  static const verifySent = 'Sent. Check your inbox.';
  static const notConfirmedYet =
      'Not confirmed yet. Tap the link in the email.';

  static String? usernameField(String? v) {
    final value = v?.trim().toLowerCase() ?? '';
    if (value.length < 3) return 'Use at least 3 characters.';
    if (value.length > 20) return 'Use 20 characters or fewer.';
    if (!RegExp(r'^[a-z0-9_]+$').hasMatch(value)) {
      return 'Use letters, numbers and _ only.';
    }
    return null;
  }

  static const termsUrl =
      'https://ferousco-dev.github.io/testflow-policy/terms.html';
  static const privacyUrl =
      'https://ferousco-dev.github.io/testflow-policy/privacy.html';

  static const _noConnection = "Can't reach TestFlow. Check your connection.";
  static const _ourSide = 'Something went wrong. Try again soon.';
  static const _google = "Google sign-in didn't work. Try again.";
  static const _wrongLogin = "That email and password don't match.";

  static String? fullNameField(String? v) =>
      (v == null || v.trim().length < 2) ? 'Enter your full name.' : null;

  static String? emailField(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Enter your email.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
      return "That email doesn't look right.";
    }
    return null;
  }

  static String? loginPassword(String? v) =>
      (v == null || v.isEmpty) ? 'Enter your password.' : null;

  /// Same rule as the backend: 8 to 72 characters, a letter and a number.
  static String? newPassword(String? v) {
    final value = v ?? '';
    if (value.isEmpty) return 'Enter your password.';
    final ok = value.length >= 8 &&
        value.length <= 72 &&
        RegExp(r'[A-Za-z]').hasMatch(value) &&
        RegExp(r'\d').hasMatch(value);
    return ok ? null : 'Use at least 8 characters, with a letter and a number.';
  }

  /// A message a student can act on, for anything sign-in can throw.
  static String forError(Object error, {bool loggingIn = false}) {
    if (error is GoogleAuthFailure) return _google;
    if (error is ApiException) {
      if (error.isNetwork) return _noConnection;
      if (error.code.startsWith('GOOGLE_')) return _google;
      if (loggingIn && error.status == 401) return _wrongLogin;
      if (error.status >= 500) return _ourSide;
      return error.message;
    }
    return _ourSide;
  }
}
