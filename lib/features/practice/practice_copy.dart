/// Every word on Practice, All subjects and the start sheet, run through the
/// humanizer (RULE.md TEXT-1).
class PracticeCopy {
  PracticeCopy._();

  static const title = 'Your subjects';
  static const search = 'Search your subjects';
  static const browseAll = 'Browse all subjects';
  static const noneYet = "You haven't picked any subjects yet.";
  static const pickSubjects = 'Pick subjects';
  static const noMatch = 'Nothing matches that.';

  static const allTitle = 'All subjects';
  static const allSearch = 'Search subjects';
  static const allLevels = 'All levels';
  static const chooseLevel = 'Choose a level';
  static const chooseTopic = 'Choose a topic';
  static const custom = 'Custom';
  static String minutes(int n) => '$n min';
  static const fewerMinutes = 'Fewer minutes';
  static const moreMinutes = 'More minutes';
  static String level(String raw) =>
      raw == 'post-utme' ? 'Post-UTME' : '$raw level';
  static const pin = 'Add to your subjects';
  static const unpin = 'Remove from your subjects';
  static const pinFailed = "Couldn't update that. Try again.";
  static const loadFailed = "Can't load subjects. Check your connection.";
  static const retry = 'Try again';

  static const topic = 'Topic';
  static const allTopics = 'All topics';
  static const questions = 'Questions';
  static const time = 'Time';
  static const paces = {'Fast': 0.5, 'Exam pace': 1.0, 'Relaxed': 2.0};
  static String summary(int q, int m) => '$q questions in $m minutes';
  static const offline = 'Downloaded. Works without data.';
  static const start = 'Start';
  static const top10 = 'Top 10';
  static const startFailed = "Couldn't start the test. Try again.";
  static const noTitle = 'A timed practice test.';
}
