import '../api/api_client.dart';
import '../models/subject.dart';
import '../offline/bank.dart';

class SubjectRepository {
  final ApiClient _client;

  const SubjectRepository(this._client);

  Future<List<Subject>> list() async {
    final data = await _client.get('/api/subjects');
    return (data['subjects'] as List<dynamic>)
        .map((s) => Subject.fromJson(s as Map<String, dynamic>))
        .toList();
  }

  Future<List<LeaderboardEntry>> leaderboard(String subjectId) async {
    final data = await _client.get('/api/subjects/$subjectId/leaderboard');
    return (data['leaderboard'] as List<dynamic>)
        .map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Topics available in a subject, with how many questions each has.
  ///
  /// The server has exposed this all along; the app simply never asked, so a
  /// student could only ever practise a whole subject at once. The website has
  /// had topic selection since launch.
  Future<List<SubjectTopic>> topics(String subjectId) async {
    final data = await _client.get('/api/subjects/$subjectId/topics');
    return (data['topics'] as List<dynamic>)
        .map((t) => SubjectTopic.fromJson(t as Map<String, dynamic>))
        .toList();
  }

  /// Every active question in a subject, answer key included, for offline use.
  ///
  /// Five minutes rather than the default sixty seconds: this is the one
  /// response in the app measured in megabytes, and it is downloaded precisely
  /// by students whose connection cannot be relied on.
  Future<QuestionBank> questionBank(String subjectId) async {
    final data = await _client.get(
      '/api/subjects/$subjectId/question-bank',
      receiveTimeout: const Duration(minutes: 5),
    );
    return QuestionBank.fromJson(data['bank'] as Map<String, dynamic>);
  }

  /// The version stamp alone - the cheap check before deciding whether a
  /// re-download is worth the student's data.
  Future<BankStamp> questionBankStamp(String subjectId) async {
    final data = await _client.get(
      '/api/subjects/$subjectId/question-bank',
      query: {'meta': 'true'},
    );
    return BankStamp.fromJson(data['bank'] as Map<String, dynamic>);
  }

  Future<List<String>> togglePin(String subjectId) async {
    final data = await _client.post('/api/subjects/$subjectId/pin');
    return (data['pinnedSubjects'] as List<dynamic>)
        .map((e) => e.toString())
        .toList();
  }
}
