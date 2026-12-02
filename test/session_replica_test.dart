import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/api/api_exception.dart';
import 'package:testflow/core/db/app_database.dart';
import 'package:testflow/core/models/exam.dart';
import 'package:testflow/core/offline/session_replica.dart';
import 'package:testflow/core/repositories/exam_repository.dart';

SyncedSession _row(String id, String code, int score, DateTime at,
        {String status = 'submitted', String? clientId}) =>
    SyncedSession(
      SessionSummary(
        id: id,
        subjectCode: code,
        status: status,
        score: status == 'submitted' ? score : null,
        correctCount: status == 'submitted' ? score ~/ 10 : null,
        totalQuestions: 10,
        startedAt: at,
        submittedAt: status == 'submitted' ? at : null,
      ),
      updatedAt: at,
      clientId: clientId,
    );

/// Serves fixed pages; records what each call asked for.
class _FakeRepo implements ExamRepository {
  _FakeRepo(this.pages, {this.failAt, this.oldServer = false});

  final List<SyncPage> pages;
  final int? failAt;
  final bool oldServer;
  final asked = <String?>[];

  @override
  Future<SyncPage> pull({String? since, int limit = 200}) async {
    asked.add(since);
    if (oldServer) {
      throw const ApiException(code: 'NOT_FOUND', message: 'nope', status: 404);
    }
    if (failAt == asked.length) {
      throw const ApiException(code: 'NETWORK_ERROR', message: 'offline', status: 0);
    }
    return pages[asked.length - 1];
  }

  @override
  Future<SessionPage> listSessions({
    int page = 1,
    int limit = 20,
    String? subject,
  }) async =>
      SessionPage(
        sessions: page == 1
            ? [_row('x', 'MTH102', 70, DateTime.utc(2026)).summary]
            : [_row('y', 'CHM102', 50, DateTime.utc(2025)).summary],
        page: page,
        hasMore: page == 1,
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late SessionReplica replica;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    replica = SessionReplica(db);
  });
  tearDown(() => db.close());

  final t = DateTime.utc(2026, 12, 1, 9);

  test('pulls every page, saves the cursor, then asks from it', () async {
    final repo = _FakeRepo([
      SyncPage(rows: [_row('a', 'MTH102', 80, t)], cursor: 'c1', hasMore: true),
      SyncPage(rows: [_row('b', 'CHM102', 40, t.add(const Duration(hours: 1)))], cursor: 'c2', hasMore: false),
      const SyncPage(rows: [], cursor: 'c2', hasMore: false),
    ]);
    expect(await replica.hasPulled('u1'), isFalse);
    expect(await replica.pull('u1', repo), 2);
    expect(repo.asked, [null, 'c1']);
    expect(await replica.hasPulled('u1'), isTrue);
    expect((await replica.all('u1')).map((s) => s.id), ['b', 'a']);

    await replica.pull('u1', repo);
    expect(repo.asked.last, 'c2');
  });

  test('a changed row replaces the old copy', () async {
    await replica.savePage('u1', SyncPage(rows: [_row('a', 'MTH102', 0, t, status: 'in_progress')], cursor: 'c1', hasMore: false));
    await replica.savePage('u1', SyncPage(rows: [_row('a', 'MTH102', 90, t)], cursor: 'c2', hasMore: false));
    final all = await replica.all('u1');
    expect(all.single.status, 'submitted');
    expect(all.single.score, 90);
  });

  test("two accounts on one phone never see each other's exams", () async {
    await replica.savePage('u1', SyncPage(rows: [_row('a', 'MTH102', 80, t)], cursor: 'x', hasMore: false));
    await replica.savePage('u2', SyncPage(rows: [_row('b', 'MTH102', 70, t)], cursor: 'y', hasMore: false));
    expect((await replica.all('u1')).map((s) => s.id), ['a']);
    expect((await replica.all('u2')).map((s) => s.id), ['b']);
  });

  test('a failed page keeps what already landed', () async {
    final repo = _FakeRepo([
      SyncPage(rows: [_row('a', 'MTH102', 80, t)], cursor: 'c1', hasMore: true),
    ], failAt: 2);
    await expectLater(replica.pull('u1', repo), throwsA(isA<ApiException>()));
    expect((await replica.all('u1')).map((s) => s.id), ['a']);
    expect(await replica.hasPulled('u1'), isTrue);
  });

  test('falls back to the history list on a server without sync', () async {
    final repo = _FakeRepo(const [], oldServer: true);
    expect(await replica.pull('u1', repo), 2);
    expect((await replica.all('u1')).map((s) => s.id), ['x', 'y']);
    expect(await replica.hasPulled('u1'), isTrue);
  });

  test('stats match the server rules', () {
    final stats = SessionReplica.statsFrom([
      _row('a', 'MTH102', 80, t).summary,
      _row('b', 'MTH102', 45, t).summary,
      _row('c', 'CHM102', 70, t).summary,
      _row('d', 'CHM102', 0, t, status: 'in_progress').summary,
    ]);
    expect(stats.totalExams, 3);
    expect(stats.averageScore, 65);
    expect(stats.bestScore, 80);
    expect(stats.totalCorrect, 8 + 4 + 7);
    expect(stats.perSubject.map((s) => s.subjectCode), ['CHM102', 'MTH102']);
    expect(stats.perSubject.last.averageScore, 63);
    expect(SessionReplica.statsFrom(const []).averageScore, 0);
  });
}
