/// Every word on History, run through the humanizer (RULE.md TEXT-1).
class HistoryCopy {
  HistoryCopy._();

  static const title = 'Your history';
  static const examsTaken = 'Exams taken';
  static const bestScore = 'Best score';
  static const subjectsDone = "Subjects you've done";
  static String examsAverage(int n, int average) =>
      '${n == 1 ? '1 exam' : '$n exams'}, average $average%';
  static String best(int x) => 'Best $x%';

  static String finishTitle(String code) => 'Finish $code?';
  static const finishLine = 'Pick up where you stopped.';
  static const continueLabel = 'Continue';

  static const lastTen = 'Last 10 scores';
  static const yourExams = 'Your exams';
  static String correct(int c, int t) => '$c of $t correct';
  static const notFinished = 'Not finished yet';
  static const waiting = 'Waiting to upload';
  static const today = 'Today';
  static const yesterday = 'Yesterday';

  static const empty = 'No exams yet.';
  static const emptyLine = 'Your subjects show up here after your first test.';
  static const startPractising = 'Start practising';
  static const emptySubject = 'No exams for this subject yet.';
  static const loadFailed = "Can't load your history.";
  static const checkConnection = 'Check your connection.';
  static const retry = 'Try again';

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// "Today", "Yesterday", or "Mon 30 Nov" (with the year when it isn't this
  /// year's).
  static String day(DateTime date, DateTime now) {
    final d = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return HistoryCopy.today;
    if (diff == 1) return HistoryCopy.yesterday;
    final base = '${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';
    return d.year == today.year ? base : '$base ${d.year}';
  }

  static String time(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}
