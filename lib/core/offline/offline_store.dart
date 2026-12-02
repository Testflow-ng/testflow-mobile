import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../db/app_database.dart';
import 'bank.dart';

/// Everything the offline features keep on the phone, in the SQLite database
/// ([AppDatabase]).
///
/// The small, often-read parts (which banks exist, the outbox, papers in
/// progress) are mirrored in memory when the store opens, so the screens that
/// ask "is this downloaded?" or "how many are waiting?" get an answer without
/// waiting. Every change is written to the database first; the mirror only
/// changes after the write succeeds. The big part, a bank's questions, is read
/// from the database when an exam starts.
///
/// - **Banks** are shared by every account on the phone and survive sign-out.
/// - **The outbox** is per user and must never be lost: it holds papers sat
///   offline that exist nowhere else yet.
/// - **Papers in progress** are per user and cleared on sign-out.
class OfflineStore {
  OfflineStore._(this.db);

  final AppDatabase db;

  static OfflineStore? _instance;

  final Map<String, BankMeta> _banks = {};
  final Map<String, OfflineAttempt> _attempts = {};
  final Map<String, ({String userId, bool pending, DateTime? sentAt})>
      _attemptState = {};
  final Map<String, Map<String, Map<String, dynamic>>> _live = {};

  static Future<OfflineStore> create({AppDatabase? database}) async {
    if (_instance != null && database == null) return _instance!;
    final store = OfflineStore._(database ?? AppDatabase.open());
    if (database == null) await store._importOldFiles();
    await store._load();
    if (database == null) _instance = store;
    return store;
  }

  Future<void> _load() async {
    _banks.clear();
    for (final b in await db.select(db.banks).get()) {
      _banks[b.subjectId] = BankMeta(
        subjectId: b.subjectId,
        subjectCode: b.subjectCode,
        subjectTitle: b.subjectTitle,
        version: b.version,
        questionCount: b.questionCount,
        bytes: b.bytes,
        downloadedAt: b.downloadedAt,
      );
    }
    _attempts.clear();
    _attemptState.clear();
    for (final a in await db.select(db.attempts).get()) {
      try {
        _attempts[a.clientId] = OfflineAttempt.fromJson(
          jsonDecode(a.data) as Map<String, dynamic>,
        ).copyWith(attempts: a.tries);
        _attemptState[a.clientId] =
            (userId: a.userId, pending: a.pending, sentAt: a.sentAt);
      } catch (error) {
        // One unreadable row must not strand the rest of the queue.
        debugPrint('OfflineStore: unreadable attempt ${a.clientId} - $error');
      }
    }
    _live.clear();
    for (final l in await db.select(db.liveSessions).get()) {
      try {
        (_live[l.userId] ??= {})[l.id] =
            jsonDecode(l.data) as Map<String, dynamic>;
      } catch (_) {
        await (db.delete(db.liveSessions)
              ..where((t) => t.userId.equals(l.userId) & t.id.equals(l.id)))
            .go();
      }
    }
  }

  // ---------------------------------------------------------------- banks

  /// Every downloaded bank, newest first.
  List<BankMeta> banks() => _banks.values.toList()
    ..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));

  BankMeta? bankMeta(String subjectId) => _banks[subjectId];

  bool hasBank(String subjectId) => _banks.containsKey(subjectId);

  Future<QuestionBank?> readBank(String subjectId) async {
    final meta = _banks[subjectId];
    if (meta == null) return null;
    try {
      final rows = await (db.select(db.bankQuestions)
            ..where((t) => t.subjectId.equals(subjectId))
            ..orderBy([(t) => OrderingTerm(expression: t.position)]))
          .get();
      return QuestionBank(
        subjectId: meta.subjectId,
        subjectCode: meta.subjectCode,
        subjectTitle: meta.subjectTitle,
        version: meta.version,
        questions: [
          for (final r in rows)
            BankQuestion.fromJson(jsonDecode(r.data) as Map<String, dynamic>),
        ],
      );
    } catch (error) {
      // A damaged bank must not brick the subject: drop it and let the
      // student download again.
      debugPrint('OfflineStore: unreadable bank $subjectId - $error');
      await removeBank(subjectId);
      return null;
    }
  }

  Future<BankMeta> writeBank(QuestionBank bank) async {
    var bytes = 0;
    final rows = <BankQuestionsCompanion>[];
    for (var i = 0; i < bank.questions.length; i++) {
      final q = bank.questions[i];
      final data = jsonEncode(q.toJson());
      bytes += utf8.encode(data).length;
      rows.add(
        BankQuestionsCompanion.insert(
          subjectId: bank.subjectId,
          questionId: q.id,
          position: i,
          data: data,
        ),
      );
    }
    final meta = BankMeta(
      subjectId: bank.subjectId,
      subjectCode: bank.subjectCode,
      subjectTitle: bank.subjectTitle,
      version: bank.version,
      questionCount: bank.questions.length,
      bytes: bytes,
      downloadedAt: DateTime.now(),
    );
    // All or nothing: a half-saved bank is never visible.
    await db.transaction(() async {
      await (db.delete(db.bankQuestions)
            ..where((t) => t.subjectId.equals(bank.subjectId)))
          .go();
      await db.batch((b) => b.insertAll(db.bankQuestions, rows));
      await db.into(db.banks).insertOnConflictUpdate(
            BanksCompanion.insert(
              subjectId: meta.subjectId,
              subjectCode: meta.subjectCode,
              subjectTitle: meta.subjectTitle,
              version: meta.version,
              questionCount: meta.questionCount,
              bytes: meta.bytes,
              downloadedAt: meta.downloadedAt,
            ),
          );
    });
    _banks[bank.subjectId] = meta;
    return meta;
  }

  Future<void> removeBank(String subjectId) async {
    await db.transaction(() async {
      await (db.delete(db.bankQuestions)
            ..where((t) => t.subjectId.equals(subjectId)))
          .go();
      await (db.delete(db.banks)..where((t) => t.subjectId.equals(subjectId)))
          .go();
    });
    _banks.remove(subjectId);
  }

  /// Total bytes across every bank, for the storage line.
  int totalBankBytes() => _banks.values.fold(0, (sum, m) => sum + m.bytes);

  Future<void> clearBanks() async {
    await db.transaction(() async {
      await db.delete(db.bankQuestions).go();
      await db.delete(db.banks).go();
    });
    _banks.clear();
  }

  // --------------------------------------------------------------- outbox

  /// Papers waiting to upload, oldest first, so history reads in order once
  /// they land.
  List<OfflineAttempt> outbox(String userId) => [
        for (final e in _attemptState.entries)
          if (e.value.userId == userId && e.value.pending) _attempts[e.key]!,
      ]..sort((a, b) => a.submittedAt.compareTo(b.submittedAt));

  Future<void> enqueue(String userId, OfflineAttempt attempt) async {
    await db.into(db.attempts).insertOnConflictUpdate(
          AttemptsCompanion.insert(
            clientId: attempt.clientId,
            userId: userId,
            data: jsonEncode(attempt.toJson()),
            pending: true,
            tries: Value(attempt.attempts),
            submittedAt: attempt.submittedAt,
          ),
        );
    _attempts[attempt.clientId] = attempt;
    _attemptState[attempt.clientId] =
        (userId: userId, pending: true, sentAt: null);
  }

  Future<void> dequeue(String userId, String clientId) async {
    await (db.delete(db.attempts)
          ..where((t) => t.clientId.equals(clientId) & t.userId.equals(userId)))
        .go();
    _attempts.remove(clientId);
    _attemptState.remove(clientId);
  }

  Future<void> markAttemptFailed(String userId, String clientId) async {
    final a = _attempts[clientId];
    if (a == null) return;
    final next = a.copyWith(attempts: a.attempts + 1);
    await (db.update(db.attempts)..where((t) => t.clientId.equals(clientId)))
        .write(AttemptsCompanion(tries: Value(next.attempts)));
    _attempts[clientId] = next;
  }

  /// Sent papers kept per user, so a result opened just as its upload lands
  /// never vanishes from under the student.
  static const _archiveLimit = 30;

  /// The server has it: no longer pending, kept for a while.
  Future<void> archive(String userId, OfflineAttempt attempt) async {
    final now = DateTime.now();
    await db.transaction(() async {
      await (db.update(db.attempts)
            ..where((t) => t.clientId.equals(attempt.clientId)))
          .write(AttemptsCompanion(
              pending: const Value(false), sentAt: Value(now)));
      final sent = await (db.select(db.attempts)
            ..where((t) => t.userId.equals(userId) & t.pending.equals(false))
            ..orderBy([(t) => OrderingTerm.desc(t.sentAt)]))
          .get();
      for (final old in sent.skip(_archiveLimit)) {
        await (db.delete(db.attempts)
              ..where((t) => t.clientId.equals(old.clientId)))
            .go();
        _attempts.remove(old.clientId);
        _attemptState.remove(old.clientId);
      }
    });
    if (_attempts.containsKey(attempt.clientId)) {
      _attemptState[attempt.clientId] =
          (userId: userId, pending: false, sentAt: now);
    }
  }

  /// The marked paper for an offline attempt, waiting or just sent.
  OfflineAttempt? attempt(String userId, String clientId) =>
      _attemptState[clientId]?.userId == userId ? _attempts[clientId] : null;

  // --------------------------------------------------------- live sessions

  Map<String, dynamic>? readLive(String userId, String id) =>
      _live[userId]?[id];

  Future<void> writeLive(
    String userId,
    String id,
    Map<String, dynamic> data,
  ) async {
    await db.into(db.liveSessions).insertOnConflictUpdate(
          LiveSessionsCompanion.insert(
            userId: userId,
            id: id,
            data: jsonEncode(data),
            updatedAt: DateTime.now(),
          ),
        );
    (_live[userId] ??= {})[id] = data;
  }

  Future<void> removeLive(String userId, String id) async {
    await (db.delete(db.liveSessions)
          ..where((t) => t.userId.equals(userId) & t.id.equals(id)))
        .go();
    _live[userId]?.remove(id);
  }

  List<Map<String, dynamic>> liveSessions(String userId) =>
      [...?_live[userId]?.values];

  // ------------------------------------------------------------ lifecycle

  /// Sign-out: unfinished papers go; the outbox stays (it's work that exists
  /// nowhere else yet, keyed by user so the next account can't see it).
  Future<void> clearLive(String userId) async {
    await (db.delete(db.liveSessions)..where((t) => t.userId.equals(userId)))
        .go();
    _live.remove(userId);
  }

  /// Account deletion: everything of theirs goes, outbox and history copy too.
  Future<void> clearUser(String userId) async {
    await db.transaction(() async {
      await (db.delete(db.attempts)..where((t) => t.userId.equals(userId)))
          .go();
      await (db.delete(db.liveSessions)..where((t) => t.userId.equals(userId)))
          .go();
      await (db.delete(db.sessions)..where((t) => t.userId.equals(userId)))
          .go();
      await (db.delete(db.syncCursors)..where((t) => t.userId.equals(userId)))
          .go();
    });
    _attemptState.removeWhere((id, s) {
      final mine = s.userId == userId;
      if (mine) _attempts.remove(id);
      return mine;
    });
    _live.remove(userId);
  }

  // ------------------------------------------------ one-time file import

  /// Earlier versions kept these as JSON files. Move them into the database
  /// once, then delete the files. A file that can't be read is skipped, never
  /// fatal.
  Future<void> _importOldFiles() async {
    final Directory root;
    try {
      root =
          Directory('${(await getApplicationSupportDirectory()).path}/offline');
    } catch (_) {
      return;
    }
    if (!root.existsSync()) return;
    await importLegacyFolder(root);
    try {
      await root.delete(recursive: true);
    } catch (error) {
      debugPrint('OfflineStore: could not remove old files - $error');
    }
  }

  @visibleForTesting
  Future<void> importLegacyFolder(Directory root) async {
    Object? read(File f) {
      try {
        return f.existsSync() ? jsonDecode(f.readAsStringSync()) : null;
      } catch (_) {
        return null;
      }
    }

    // Banks.
    final banksDir = Directory('${root.path}/banks');
    final manifest = read(File('${banksDir.path}/manifest.json'));
    if (manifest is Map<String, dynamic>) {
      for (final id in manifest.keys) {
        final raw = read(File('${banksDir.path}/$id.json'));
        if (raw is! Map<String, dynamic>) continue;
        try {
          await writeBank(QuestionBank.fromJson(raw));
        } catch (_) {}
      }
    }

    // Outbox and sent papers, per user.
    final outboxRoot = Directory('${root.path}/outbox');
    if (outboxRoot.existsSync()) {
      for (final dir in outboxRoot.listSync().whereType<Directory>()) {
        final userId = dir.uri.pathSegments.where((s) => s.isNotEmpty).last;
        for (final (file, pending) in [
          ('queue.json', true),
          ('sent.json', false)
        ]) {
          final raw = read(File('${dir.path}/$file'));
          if (raw is! List) continue;
          for (final row in raw.whereType<Map<String, dynamic>>()) {
            try {
              final a = OfflineAttempt.fromJson(row);
              await enqueue(userId, a);
              if (!pending) await archive(userId, a);
            } catch (_) {}
          }
        }
      }
    }

    // Papers in progress, per user.
    final liveRoot = Directory('${root.path}/live');
    if (liveRoot.existsSync()) {
      for (final dir in liveRoot.listSync().whereType<Directory>()) {
        final userId = dir.uri.pathSegments.where((s) => s.isNotEmpty).last;
        for (final f in dir.listSync().whereType<File>()) {
          final raw = read(f);
          if (raw is Map<String, dynamic> && raw['id'] is String) {
            await writeLive(userId, raw['id'] as String, raw);
          }
        }
      }
    }
  }
}
