/// Every word on the exam screens, run through the humanizer (RULE.md TEXT-1).
class ExamCopy {
  ExamCopy._();

  static String questionOf(int n, int total) => 'Question $n of $total';
  static String questionChip(int n) => 'Question $n';
  static const clearAnswer = 'Clear answer';
  static const next = 'Next';
  static const previous = 'Previous question';
  static const submit = 'Submit';
  static const close = 'End exam';

  static const mark = 'Mark for review';
  static const marked = 'Marked';
  static const allQuestions = 'All questions';
  static const calculator = 'Calculator';
  static const textSize = 'Text size';
  static const rules = 'Exam rules';

  static const timeLeft = 'Time left';

  // Strike banner.
  static String strike(int n) => 'You left the app. That\'s strike $n of 3.';
  static const strikeLine = 'Three strikes and your exam submits itself.';
  static const saveFailed = "Couldn't save that answer. Check your connection.";

  // Palette sheet.
  static const paletteTitle = 'All questions';
  static const answered = 'Answered';
  static const skipped = 'Skipped';
  static const current = 'Current';

  // Rules sheet.
  static const rulesTitle = 'Exam rules';
  static const rulesLead = 'Four things to know before you start.';
  static const rulesList = [
    'The timer keeps running even if you leave the app.',
    'Leaving the app counts as a strike. Three strikes and your exam submits itself.',
    'When time runs out, your answers are submitted for you.',
    'Every answer saves straight away, even with no connection.',
  ];
  static const gotIt = 'Got it';

  // Submit sheet.
  static const submitTitle = 'Submit your exam?';
  static const allAnswered = 'You answered every question. Nice work.';
  static const reviewLead = 'Check the numbers before you hand it in.';
  static const skippedScoreZero = 'Skipped questions score zero.';
  static const goToSkipped = 'Go to first skipped';
  static const keepGoing = 'Keep going';
  static String minutesLeft(int seconds) {
    final m = (seconds / 60).ceil();
    return m <= 1 ? 'Under a minute left' : '$m minutes left';
  }

  // Time up.
  static const timeUp = "Time's up";
  static const submitting = 'Submitting your answers…';

  static const loadFailed = "Can't open this exam.";
  static const checkConnection = 'Check your connection.';
  static const retry = 'Try again';
}
