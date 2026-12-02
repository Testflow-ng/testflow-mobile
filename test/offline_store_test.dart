import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testflow/core/db/app_database.dart';
import 'package:testflow/core/models/exam.dart';
import 'package:testflow/core/offline/bank.dart';
import 'package:testflow/core/offline/offline_store.dart';

QuestionBank _bank(String id, int n) => QuestionBank(
      subjectId: id,
      subjectCode: 'MTH$id',
      subjectTitle: 'Maths $id',
      version: 'v1',
      questions: [
        for (var i = 0; i < n; i++)
          BankQuestion(
            id: 'q$i',
            stem: 'Q$i',
            options: const ['a', 'b', 'c'],
            correctIndex: i % 3,
          ),
      ],
    );

OfflineAttempt _attempt(String id, DateTime at) => OfflineAttempt(
      clientId: id,
      subjectCode: 'MTH102',
      startedAt: at.subtract(const Duration(minutes: 10)),
      submittedAt: at,
      durationMinutes: 15,
      answers: const [OfflineAnswer(questionId: 'q0', selectedOption: 1)],
      result: ExamResult(
        id: id,
        subjectCode: 'MTH102',
        score: 100,
        correctCount: 1,
        totalQuestions: 1,
        durationMinutes: 15,
        questions: const [],
      ),
    );

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  late File file;
  Future<OfflineStore> open() =>
      OfflineStore.create(database: AppDatabase(NativeDatabase(file)));

  setUp(() {
    dir = Directory.systemTemp.createTempSync('tf_store');
    file = File('${dir.path}/db.sqlite');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('banks save whole, read back in order, survive a restart', () async {
    final s = await open();
    await s.writeBank(_bank('1', 5));
    expect(s.hasBank('1'), isTrue);
    expect(s.bankMeta('1')!.questionCount, 5);
    expect(s.totalBankBytes(), greaterThan(0));
    await s.db.close();

    final again = await open();
    final bank = await again.readBank('1');
    expect(bank!.questions.map((q) => q.id), ['q0', 'q1', 'q2', 'q3', 'q4']);
    expect(bank.questions[2].correctIndex, 2);

    await again.writeBank(_bank('1', 2));
    expect((await again.readBank('1'))!.questions.length, 2);
    await again.removeBank('1');
    expect(again.hasBank('1'), isFalse);
    expect(await again.readBank('1'), isNull);
    await again.db.close();
  });

  test('outbox keeps order, counts tries, archives and survives restart',
      () async {
    final s = await open();
    final now = DateTime(2026, 12, 2, 12);
    await s.enqueue('u1', _attempt('b', now));
    await s.enqueue('u1', _attempt('a', now.subtract(const Duration(hours: 1))));
    await s.enqueue('u2', _attempt('c', now));
    expect(s.outbox('u1').map((a) => a.clientId), ['a', 'b']);
    await s.markAttemptFailed('u1', 'a');
    await s.db.close();

    final again = await open();
    expect(again.outbox('u1').first.attempts, 1);
    await again.archive('u1', again.outbox('u1').first);
    expect(again.outbox('u1').map((a) => a.clientId), ['b']);
    expect(again.attempt('u1', 'a'), isNotNull, reason: 'kept after sending');
    expect(again.attempt('u2', 'a'), isNull, reason: "not another user's");
    await again.db.close();
  });

  test('sign-out clears papers in progress but keeps the outbox', () async {
    final s = await open();
    await s.writeLive('u1', 'local-1', {'id': 'local-1', 'x': 1});
    await s.enqueue('u1', _attempt('a', DateTime(2026)));
    expect(s.liveSessions('u1').length, 1);
    await s.clearLive('u1');
    expect(s.liveSessions('u1'), isEmpty);
    expect(s.outbox('u1').length, 1);
    await s.clearUser('u1');
    expect(s.outbox('u1'), isEmpty);
    await s.db.close();
  });

  test('imports the old JSON files once', () async {
    final legacy = Directory('${dir.path}/offline');
    final banks = Directory('${legacy.path}/banks')..createSync(recursive: true);
    File('${banks.path}/s1.json').writeAsStringSync(jsonEncode(_bank('s1', 3).toJson()));
    File('${banks.path}/manifest.json').writeAsStringSync(jsonEncode({'s1': {}}));
    final out = Directory('${legacy.path}/outbox/u1')..createSync(recursive: true);
    File('${out.path}/queue.json').writeAsStringSync(
      jsonEncode([_attempt('p1', DateTime(2026, 12, 1)).toJson()]),
    );
    final live = Directory('${legacy.path}/live/u1')..createSync(recursive: true);
    File('${live.path}/local-9.json').writeAsStringSync(jsonEncode({'id': 'local-9'}));
    File('${live.path}/broken.json').writeAsStringSync('{not json');

    final s = await open();
    await s.importLegacyFolder(legacy);
    expect(s.hasBank('s1'), isTrue);
    expect((await s.readBank('s1'))!.questions.length, 3);
    expect(s.outbox('u1').single.clientId, 'p1');
    expect(s.liveSessions('u1').single['id'], 'local-9');
    await s.db.close();
  });
}
