/// Every word on the result page, run through the humanizer (RULE.md TEXT-1).
class ResultCopy {
  ResultCopy._();

  static String headline(int score) => score >= 70
      ? 'Great work!'
      : score >= 50
          ? 'Good effort'
          : 'Keep practising';
  static String line(int score) => score >= 70
      ? "You know this. Keep it up."
      : score >= 50
          ? 'You passed. A bit more and it sticks.'
          : 'Every try teaches you something.';
  static String correctOf(int c, int t) => '$c of $t correct';
  static String minutes(int m) => m == 1 ? '1 minute' : '$m minutes';

  static const correct = 'Correct';
  static const wrong = 'Wrong';
  static const skipped = 'Skipped';

  static const review = 'Review answers';
  static const all = 'All';
  static String question(int n) => 'Question $n';
  static const yourAnswer = 'Your answer';
  static const rightAnswer = 'Right answer';
  static const why = 'Why';
  static const noneHere = 'Nothing here.';

  static const close = 'Close';

  static const loadFailed = "Can't load your result.";
  static const checkConnection = 'Check your connection.';
  static const retry = 'Try again';
}
