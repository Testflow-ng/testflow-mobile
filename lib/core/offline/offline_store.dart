import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'bank.dart';

/// Everything the offline features keep on the phone.
///
/// ## The three things stored, and why they are stored differently
///
/// **Banks** are large and shared. A subject's questions are the same
/// whichever student is signed in, so they live outside any per-user folder and
/// survive a sign-out - otherwise switching accounts on a shared handset would
/// throw away a download that took twenty minutes over a bad connection. A
/// separate manifest holds the small facts the downloads screen needs, so
/// listing them never parses a megabyte of questions.
///
/// **The outbox** is per user and must never be lost. It holds papers already
/// sat, which is the one kind of data in this app that cannot be re-derived
/// from anywhere else. It is written whole on every change: a few kilobytes,
/// and an atomic replace is worth more here than an append log would be.
///
/// **Live sessions** are per user and disposable. If the phone dies mid-paper
/// the student resumes from the last saved answer; if the file is corrupt the
/// worst case is one lost practice attempt.
///
/// ## Why files rather than SharedPreferences
///
/// Same reason as [ResponseCache]: SharedPreferences loads its whole store into
/// memory on the platform thread at startup, and a question bank parked there
/// would make every cold start slower to save one that happens rarely.
class OfflineStore {
  OfflineStore._(this._root);

  final Directory _root;

  static OfflineStore? _instance;

  static Future<OfflineStore> create() async {
    if (_instance != null) return _instance!;
    final support = await getApplicationSupportDirectory();
    final root = Directory('${support.path}/offline');
    if (!root.existsSync()) root.createSync(recursive: true);
    return _instance = OfflineStore._(root);
  }

  Directory get _banksDir => _ensure('${_root.path}/banks');

  Directory _outboxDir(String userId) =>
      _ensure('${_root.path}/outbox/${_safe(userId)}');

  Directory _liveDir(String userId) =>
      _ensure('${_root.path}/live/${_safe(userId)}');

  Directory _ensure(String path) {
    final dir = Directory(path);
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  /// Ids come from the server and are hex, but a stray one must never be able
  /// to walk out of the folder it belongs in.
  static String _safe(String id) =>
      id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');

  // ---------------------------------------------------------------- banks

  File _bankFile(String subjectId) =>
      File('${_banksDir.path}/${_safe(subjectId)}.json');

  File get _manifestFile => File('${_banksDir.path}/manifest.json');

  /// Every downloaded bank, newest first. Cheap: reads one small file.
  List<BankMeta> banks() {
    final raw = _readJson(_manifestFile);
    if (raw is! Map<String, dynamic>) return const [];
    final metas = raw.values
        .whereType<Map<String, dynamic>>()
        .map(BankMeta.fromJson)
        .toList()
      ..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
    return metas;
  }

  BankMeta? bankMeta(String subjectId) {
    final raw = _readJson(_manifestFile);
    if (raw is! Map<String, dynamic>) return null;
    final entry = raw[subjectId];
    if (entry is! Map<String, dynamic>) return null;
    return BankMeta.fromJson(entry);
  }

  bool hasBank(String subjectId) =>
      bankMeta(subjectId) != null && _bankFile(subjectId).existsSync();

  QuestionBank? readBank(String subjectId) {
    final file = _bankFile(subjectId);
    if (!file.existsSync()) return null;
    try {
      return QuestionBank.fromJson(
        jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
      );
    } catch (error) {
      // A half-written file must not brick the subject. Drop it and let the
      // student download again.
      debugPrint('OfflineStore: unreadable bank $subjectId - $error');
      removeBank(subjectId);
      return null;
    }
  }

  Future<BankMeta> writeBank(QuestionBank bank) async {
    final payload = jsonEncode(bank.toJson());
    await _writeAtomic(_bankFile(bank.subjectId), payload);

    final meta = BankMeta(
      subjectId: bank.subjectId,
      subjectCode: bank.subjectCode,
      subjectTitle: bank.subjectTitle,
      version: bank.version,
      questionCount: bank.questions.length,
      bytes: utf8.encode(payload).length,
      downloadedAt: DateTime.now(),
    );

    final manifest = _readJson(_manifestFile);
    final map = manifest is Map<String, dynamic>
        ? Map<String, dynamic>.from(manifest)
        : <String, dynamic>{};
    map[bank.subjectId] = meta.toJson();
    await _writeAtomic(_manifestFile, jsonEncode(map));

    return meta;
  }

  Future<void> removeBank(String subjectId) async {
    final file = _bankFile(subjectId);
    if (file.existsSync()) await file.delete();

    final manifest = _readJson(_manifestFile);
    if (manifest is Map<String, dynamic>) {
      final map = Map<String, dynamic>.from(manifest)..remove(subjectId);
      await _writeAtomic(_manifestFile, jsonEncode(map));
    }
  }

  /// Total bytes across every bank, for the line the settings screen prints.
  int totalBankBytes() => banks().fold(0, (sum, meta) => sum + meta.bytes);

  // --------------------------------------------------------------- outbox

  File _outboxFile(String userId) =>
      File('${_outboxDir(userId).path}/queue.json');

  /// Papers waiting to sync, oldest first - they are flushed in the order they
  /// were sat, so a student's history reads correctly once it lands.
  List<OfflineAttempt> outbox(String userId) {
    final raw = _readJson(_outboxFile(userId));
    if (raw is! List) return const [];
    final attempts = <OfflineAttempt>[];
    for (final entry in raw) {
      if (entry is! Map<String, dynamic>) continue;
      try {
        attempts.add(OfflineAttempt.fromJson(entry));
      } catch (error) {
        // One unreadable row must not strand the rest of the queue.
        debugPrint('OfflineStore: dropping unreadable outbox row - $error');
      }
    }
    attempts.sort((a, b) => a.submittedAt.compareTo(b.submittedAt));
    return attempts;
  }

  Future<void> enqueue(String userId, OfflineAttempt attempt) async {
    final queue = outbox(userId)
        .where((a) => a.clientId != attempt.clientId)
        .toList()
      ..add(attempt);
    await _writeOutbox(userId, queue);
  }

  Future<void> dequeue(String userId, String clientId) async {
    final queue = outbox(userId).where((a) => a.clientId != clientId).toList();
    await _writeOutbox(userId, queue);
  }

  Future<void> markAttemptFailed(String userId, String clientId) async {
    final queue = [
      for (final a in outbox(userId))
        if (a.clientId == clientId) a.copyWith(attempts: a.attempts + 1) else a,
    ];
    await _writeOutbox(userId, queue);
  }

  Future<void> _writeOutbox(String userId, List<OfflineAttempt> queue) =>
      _writeAtomic(
        _outboxFile(userId),
        jsonEncode(queue.map((a) => a.toJson()).toList()),
      );

  File _archiveFile(String userId) =>
      File('${_outboxDir(userId).path}/sent.json');

  /// Attempts that have synced, kept briefly.
  ///
  /// Deleting one the moment the server acknowledged it would break the
  /// obvious thing: the student taps their result, the flush lands while the
  /// screen is opening, and the paper they just sat is suddenly gone. Holding
  /// the last few costs a few kilobytes and makes that impossible.
  static const _archiveLimit = 30;

  Future<void> archive(String userId, OfflineAttempt attempt) async {
    final kept = [
      attempt,
      ..._archived(userId).where((a) => a.clientId != attempt.clientId),
    ].take(_archiveLimit).toList();

    await _writeAtomic(
      _archiveFile(userId),
      jsonEncode(kept.map((a) => a.toJson()).toList()),
    );
    await dequeue(userId, attempt.clientId);
  }

  List<OfflineAttempt> _archived(String userId) {
    final raw = _readJson(_archiveFile(userId));
    if (raw is! List) return const [];
    final out = <OfflineAttempt>[];
    for (final row in raw.whereType<Map<String, dynamic>>()) {
      try {
        out.add(OfflineAttempt.fromJson(row));
      } catch (_) {
        // Skip an unreadable row rather than losing the rest.
      }
    }
    return out;
  }

  /// The marked paper for an offline attempt, whether it is still waiting or
  /// has just gone up. This is what the result screen reads.
  OfflineAttempt? attempt(String userId, String clientId) {
    for (final a in outbox(userId)) {
      if (a.clientId == clientId) return a;
    }
    for (final a in _archived(userId)) {
      if (a.clientId == clientId) return a;
    }
    return null;
  }

  // --------------------------------------------------------- live sessions

  File _liveFile(String userId, String id) =>
      File('${_liveDir(userId).path}/${_safe(id)}.json');

  Map<String, dynamic>? readLive(String userId, String id) {
    final file = _liveFile(userId, id);
    if (!file.existsSync()) return null;
    try {
      return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    } catch (error) {
      debugPrint('OfflineStore: unreadable live session $id - $error');
      unawaitedDelete(file);
      return null;
    }
  }

  Future<void> writeLive(String userId, String id, Map<String, dynamic> data) =>
      _writeAtomic(_liveFile(userId, id), jsonEncode(data));

  Future<void> removeLive(String userId, String id) async {
    final file = _liveFile(userId, id);
    if (file.existsSync()) await file.delete();
  }

  /// Any unfinished offline paper, so home can offer to resume it the way it
  /// does for a server session.
  List<Map<String, dynamic>> liveSessions(String userId) {
    final dir = _liveDir(userId);
    final out = <Map<String, dynamic>>[];
    for (final entity in dir.listSync()) {
      if (entity is! File || !entity.path.endsWith('.json')) continue;
      try {
        final data = jsonDecode(entity.readAsStringSync());
        if (data is Map<String, dynamic>) out.add(data);
      } catch (_) {
        unawaitedDelete(entity);
      }
    }
    return out;
  }

  // ------------------------------------------------------------ lifecycle

  /// Sign-out.
  ///
  /// Unfinished papers go - they are practice, and the next person to sign in
  /// on this phone should not find someone's half-done exam. The **outbox
  /// stays**: it holds work already sat that exists nowhere else yet, and
  /// signing out is not consent to throw it away. It is keyed by user id, so
  /// the next account cannot see it, and it flushes when its owner signs back
  /// in.
  Future<void> clearLive(String userId) async {
    final dir = _liveDir(userId);
    if (dir.existsSync()) await dir.delete(recursive: true);
  }

  /// Account deletion. Now everything of theirs goes, outbox included - there
  /// is no longer an account for it to sync to.
  Future<void> clearUser(String userId) async {
    for (final dir in [_outboxDir(userId), _liveDir(userId)]) {
      if (dir.existsSync()) await dir.delete(recursive: true);
    }
  }

  /// Explicit "free up space", from the downloads screen.
  Future<void> clearBanks() async {
    if (_banksDir.existsSync()) {
      await _banksDir.delete(recursive: true);
      _banksDir.createSync(recursive: true);
    }
  }

  // -------------------------------------------------------------- plumbing

  Object? _readJson(File file) {
    if (!file.existsSync()) return null;
    try {
      return jsonDecode(file.readAsStringSync());
    } catch (error) {
      debugPrint('OfflineStore: unreadable ${file.path} - $error');
      return null;
    }
  }

  /// Write beside the target and rename over it.
  ///
  /// A phone that dies mid-write is the ordinary case for this feature -
  /// students hit "download" and put the handset in a pocket. Renaming is
  /// atomic on both platforms' filesystems, so the reader sees either the old
  /// file or the new one and never a truncated half.
  Future<void> _writeAtomic(File file, String contents) async {
    final temp = File('${file.path}.tmp');
    try {
      await temp.writeAsString(contents, flush: true);
      await temp.rename(file.path);
    } catch (error) {
      debugPrint('OfflineStore: could not write ${file.path} - $error');
      if (temp.existsSync()) {
        try {
          await temp.delete();
        } catch (_) {
          // Nothing useful to do; the next write overwrites it.
        }
      }
      rethrow;
    }
  }

  void unawaitedDelete(File file) {
    file.delete().catchError((_) => file);
  }
}
