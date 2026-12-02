/// Every word on Progress, run through the humanizer (RULE.md TEXT-1).
class ProgressCopy {
  ProgressCopy._();

  static const title = 'Your progress';
  static String level(int n) => 'Level $n';
  static String xpToNext(int xp, int next) => '$xp XP to level $next';
  static String totalXp(int xp) => '$xp XP';
  static String streak(int n) => n == 1 ? '1 day streak' : '$n day streak';

  static const correctAnswers = 'Correct answers';
  static const badgesEarned = 'Badges earned';
  static String outOf(int a, int b) => '$a of $b';

  static const thisMonth = 'This month';
  static String daysThisMonth(int n) =>
      n == 1 ? '1 day this month' : '$n days this month';
  static const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  static const badges = 'Badges';
  static const earned = 'Earned';

  static const empty = 'Finish your first exam and this page fills up.';
  static const loadFailed = "Can't load your progress.";
  static const checkConnection = 'Check your connection.';
  static const retry = 'Try again';
}
