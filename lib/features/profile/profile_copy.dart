/// Every word on Profile, run through the humanizer (RULE.md TEXT-1).
class ProfileCopy {
  ProfileCopy._();

  static const share = 'Share';
  static const changePhoto = 'Change your photo';
  static const editName = 'Change your name';

  static String level(int n) => 'Level $n';
  static String xpToNext(int xp, int next) => '$xp XP to level $next';
  static String streak(int n) => n == 1 ? '1 day streak' : '$n day streak';
  static const seeBadges = 'See your badges';

  static const mySubjects = 'My subjects';
  static String subjectCount(int n) => n == 1 ? '1 subject' : '$n subjects';
  static const pickSubjects = "Pick what you're studying";
  static const downloads = 'Downloads';
  static const downloadsEmpty = 'Keep subjects on this phone';
  static String downloadsLine(int n, String size) =>
      '${subjectCount(n)}, $size';
  static const reminders = 'Evening reminders';
  static const remindersLine = 'Two nudges between 8pm and midnight';
  static const remindersBlocked =
      'Notifications are off for TestFlow. Turn them on in your phone settings.';
  static const changePassword = 'Change password';
  static const support = 'Contact support';
  static const supportLine = "Email us and we'll help";
  static const privacy = 'Privacy policy';
  static const terms = 'Terms of service';
  static const invite = 'Invite a friend';
  static const rate = 'Rate TestFlow';

  static const signOut = 'Sign out';
  static const deleteAccount = 'Delete account';
  static String version(String v) => 'TestFlow $v';

  // Photo sheet.
  static const photoTitle = 'Profile photo';
  static const takePhoto = 'Take a photo';
  static const choosePhoto = 'Choose from your photos';
  static const removePhoto = 'Remove photo';
  static const photoFailed = "Couldn't update your photo. Try again.";

  // Name sheet.
  static const nameTitle = 'Change your name';
  static const nameLead = 'This is the name on leaderboards.';
  static const save = 'Save';

  // Password sheet.
  static const passwordTitle = 'Change password';
  static const passwordLead = "You'll sign in again after this.";
  static const currentPassword = 'Current password';
  static const newPassword = 'New password';

  // Sign out sheet.
  static const signOutTitle = 'Sign out?';
  static const signOutLead = 'You can sign back in any time.';
  static const staySignedIn = 'Stay signed in';

  // Delete sheet.
  static const deleteTitle = 'Delete your account?';
  static const deleteLead = 'Your exams and progress go for good.';
  static const deleteButton = 'Delete my account';
  static const keepAccount = 'Keep my account';
  static const linkFailed = "Couldn't open that. Try again.";
  static const somethingWrong = 'Something went wrong. Try again.';
}
