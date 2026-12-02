/// Every word on Home, run through the humanizer (RULE.md TEXT-1).
class HomeCopy {
  HomeCopy._();

  static String greeting(String name) => 'Hey, $name';
  static String level(int n) => 'Level $n';
  static const title = 'Your progress\ntoday';

  static String continueTitle(String code) => 'Pick up $code';
  static const continueLine = 'Finish the test you started.';
  static const continueButton = 'Continue';

  static String startTitle(String code) => 'Ready for $code?';
  static const startLine = 'A timed test, just like exam day.';
  static const startButton = 'Start';

  static const pickTitle = 'Pick your subjects';
  static const pickLine = "Choose what you're studying first.";
  static const pickButton = 'Pick subjects';

  static const examsTaken = 'Exams taken';
  static const averageScore = 'Average score';

  static const yourSubjects = 'Your subjects';
  static const seeAll = 'See all';
  static String questions(int n) => '$n questions';
  static String best(int x) => 'Best $x%';
  static const newSubject = 'New';

  static const thisWeek = 'This week';
  static const emptyWeek = 'Take your first practice test.';
  static const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  static String streak(int n) => '$n day streak';
  static const openHistory = 'Open history';
}
