import 'package:drift/drift.dart';

import '../api/api_exception.dart';
import '../db/app_database.dart';
import '../models/exam.dart';
import '../repositories/exam_repository.dart';

/// The phone's copy of the student's exam history.
///
/// Filled by pulling from the server (`GET /api/sync/pull`), page by page,
/// from where the last pull stopped. History and stats read from here, so
/// they open instantly and still work with no connection.
class SessionReplica {
  SessionReplica(this.db);

  final AppDatabase db;

  static const _cursor = 'sessions';

  /// Every exam this phone knows about for [userId], newest first.
  Future<List<SessionSummary>> all(String userId) async {
    final rows = await (db.select(db.sessions)
          ..where((t) => t.userId.equals(userId))
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.startedAt,
                  mode: OrderingMode.desc,
                  nulls: NullsOrder.last,
                ),
            (t) => OrderingTerm.desc(t.id),
          ]))
        .get();
    return [
      for (final r in rows)
        SessionSummary(
          id: r.id,
          subjectCode: r.subjectCode,
          status: r.status,
          score: r.score,
          correctCount: r.correctCount,
          totalQuestions: r.totalQuestions,
          startedAt: r.startedAt,
          submittedAt: r.submittedAt,
        ),
    ];
  }

  /// True once a pull has completed for [userId] at least once.
  Future<bool> hasPulled(String userId) async =>
      await _readCursor(userId) != null;

  Future<String?> _readCursor(String userId) async {
    final row = await (db.select(db.syncCursors)
          ..where((t) => t.userId.equals(userId) & t.name.equals(_cursor)))
        .getSingleOrNull();
    return row?.value;
  }

  /// Saves a page of rows and, in the same transaction, the cursor after
  /// them, so a crash between the two can never skip rows.
  Future<void> savePage(String userId, SyncPage page) async {
    await db.transaction(() async {
      await db.batch((b) {
        for (final row in page.rows) {
          final s = row.summary;
          b.insert(
            db.sessions,
            SessionsCompanion.insert(
              id: s.id,
              userId: userId,
              subjectCode: s.subjectCode,
              status: s.status,
              score: Value(s.score),
              correctCount: Value(s.correctCount),
              totalQuestions: s.totalQuestions,
              startedAt: Value(s.startedAt),
              submittedAt: Value(s.submittedAt),
              updatedAt: Value(row.updatedAt),
              clientId: Value(row.clientId),
            ),
            mode: InsertMode.insertOrReplace,
          );
        }
      });
      // An empty first pull still has to count as "pulled".
      final cursor = page.cursor ?? '';
      await db.into(db.syncCursors).insertOnConflictUpdate(
            SyncCursorsCompanion.insert(
              userId: userId,
              name: _cursor,
              value: cursor,
            ),
          );
    });
  }

  /// Pulls every change since the last pull. Throws on a network failure,
  /// leaving everything already saved in place.
  Future<int> pull(String userId, ExamRepository repository) async {
    try {
      return await _pull(userId, repository);
    } on ApiException catch (e) {
      // A server without the sync endpoint yet: copy the history list
      // instead, so the app works before and after the backend update.
      if (e.status == 404) return _pullFromList(userId, repository);
      rethrow;
    }
  }

  Future<int> _pullFromList(String userId, ExamRepository repository) async {
    final rows = <SyncedSession>[];
    for (var page = 1; page <= 100; page++) {
      final p = await repository.listSessions(page: page, limit: 50);
      rows.addAll(p.sessions.map(SyncedSession.new));
      if (!p.hasMore) break;
    }
    // No cursor: the next pull copies the list again from the top.
    await savePage(userId, SyncPage(rows: rows, hasMore: false));
    return rows.length;
  }

  Future<int> _pull(String userId, ExamRepository repository) async {
    var since = await _readCursor(userId);
    if (since != null && since.isEmpty) since = null;
    var count = 0;
    for (var guard = 0; guard < 500; guard++) {
      final page = await repository.pull(since: since);
      await savePage(userId, page);
      count += page.rows.length;
      if (!page.hasMore || page.cursor == null) break;
      since = page.cursor;
    }
    return count;
  }

  /// The same numbers the server's /stats gives, worked out on the phone from
  /// finished exams.
  static StudentStats statsFrom(Iterable<SessionSummary> sessions) {
    final done = sessions
        .where((s) => s.status == 'submitted' && s.score != null)
        .toList();
    int avg(Iterable<int> xs) =>
        xs.isEmpty ? 0 : (xs.reduce((a, b) => a + b) / xs.length).round();
    int best(Iterable<int> xs) =>
        xs.isEmpty ? 0 : xs.reduce((a, b) => a > b ? a : b);

    final bySubject = <String, List<int>>{};
    for (final s in done) {
      (bySubject[s.subjectCode] ??= []).add(s.score!);
    }
    final codes = bySubject.keys.toList()..sort();
    return StudentStats(
      totalExams: done.length,
      averageScore: avg(done.map((s) => s.score!)),
      bestScore: best(done.map((s) => s.score!)),
      totalCorrect: done.fold(0, (sum, s) => sum + (s.correctCount ?? 0)),
      totalAnswered: done.fold(0, (sum, s) => sum + s.totalQuestions),
      perSubject: [
        for (final c in codes)
          SubjectStats(
            subjectCode: c,
            attempts: bySubject[c]!.length,
            averageScore: avg(bySubject[c]!),
            bestScore: best(bySubject[c]!),
          ),
      ],
    );
  }
}
