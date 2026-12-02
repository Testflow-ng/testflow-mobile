import '../api/api_client.dart';
import '../models/exam.dart';
import '../offline/bank.dart';

class ExamRepository {
  final ApiClient _client;

  const ExamRepository(this._client);

  Future<ExamSession> start({
    required String subject,
    int? questionCount,
    int? durationMinutes,
    String? topicId,
  }) async {
    final data = await _client.post('/api/exam-sessions', body: {
      'subject': subject,
      if (questionCount != null) 'questionCount': questionCount,
      if (durationMinutes != null) 'durationMinutes': durationMinutes,
      // Omitted entirely for "everything": the endpoint's body schema is
      // strict, and sending topicId: null is rejected rather than ignored.
      if (topicId != null) 'topicId': topicId,
    });
    return ExamSession.fromJson(data['session'] as Map<String, dynamic>);
  }

  Future<ExamSession> getSession(String id) async {
    final data = await _client.get('/api/exam-sessions/$id');
    return ExamSession.fromJson(data['session'] as Map<String, dynamic>);
  }

  Future<void> saveAnswer(
    String id, {
    required int questionIndex,
    int? selectedOption,
    bool clearSelection = false,
    bool? markedForReview,
  }) {
    return _client.patch('/api/exam-sessions/$id/answer', body: {
      'questionIndex': questionIndex,
      if (clearSelection)
        'selectedOption': null
      else if (selectedOption != null)
        'selectedOption': selectedOption,
      if (markedForReview != null) 'markedForReview': markedForReview,
    });
  }

  Future<({int strikes, String status})> recordStrike(String id) async {
    final data = await _client.post('/api/exam-sessions/$id/strike');
    final result = data['result'] as Map<String, dynamic>;
    return (
      strikes: (result['strikes'] as num?)?.toInt() ?? 0,
      status: result['status'] as String? ?? 'in_progress',
    );
  }

  Future<ExamResult> submit(String id) async {
    final data = await _client.post('/api/exam-sessions/$id/submit');
    return ExamResult.fromJson(data['result'] as Map<String, dynamic>);
  }

  Future<ExamResult> getResult(String id) async {
    final data = await _client.get('/api/exam-sessions/$id/result');
    return ExamResult.fromJson(data['result'] as Map<String, dynamic>);
  }

  /// One page of attempts, newest first.
  ///
  /// `hasMore` comes from the server asking for one row beyond the page, so
  /// the client never has to guess whether a short page means the end.
  Future<SessionPage> listSessions({
    int page = 1,
    int limit = 20,
    String? subject,
  }) async {
    final data = await _client.get(
      '/api/exam-sessions',
      query: {
        'page': page,
        'limit': limit,
        if (subject != null) 'subject': subject,
      },
    );
    return SessionPage(
      sessions: (data['sessions'] as List<dynamic>)
          .map((s) => SessionSummary.fromJson(s as Map<String, dynamic>))
          .toList(),
      page: (data['page'] as num?)?.toInt() ?? page,
      // Absent on an older server, which then behaves exactly as before: one
      // page and no infinite scroll.
      hasMore: data['hasMore'] as bool? ?? false,
    );
  }

  /// Hand one offline paper back to the server, which marks it again from its
  /// own copy of the questions and returns the row it stored.
  ///
  /// Idempotent on the attempt's client id, so a retry after a response that
  /// never arrived is free rather than a second entry in the student's
  /// history.
  Future<SessionSummary> syncOfflineAttempt(OfflineAttempt attempt) async {
    final data = await _client.post(
      '/api/exam-sessions/offline',
      body: attempt.toSyncBody(),
    );
    return SessionSummary.fromJson(data['session'] as Map<String, dynamic>);
  }

  Future<StudentStats> getStats() async {
    final data = await _client.get('/api/exam-sessions/stats');
    return StudentStats.fromJson(data['stats'] as Map<String, dynamic>);
  }
}
