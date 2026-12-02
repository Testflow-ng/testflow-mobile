import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_exception.dart';
import '../models/exam.dart';
import '../providers/api_providers.dart';
import '../providers/auth_provider.dart';
import 'bank.dart';
import 'exam_engine.dart';
import 'offline_exam.dart';
import 'offline_store.dart';
import 'offline_sync.dart';

/// Set once at startup, next to the other singletons.
final offlineStoreProvider = Provider<OfflineStore>(
  (ref) => throw UnimplementedError('offlineStoreProvider must be overridden'),
);

/// The signed-in student, or a stable stand-in.
///
/// Nobody signed in cannot sit an exam, so nothing is ever filed under this,
/// but the store needs *some* key and a null one would share a folder with the
/// last person who was signed in.
final _offlineUserIdProvider = Provider<String>(
  (ref) => ref.watch(authProvider.select((s) => s.user?.id)) ?? '_signed_out',
);

final offlineExamProvider = Provider<OfflineExam>(
  (ref) => OfflineExam(
    ref.watch(offlineStoreProvider),
    ref.watch(_offlineUserIdProvider),
  ),
);

/// What every exam screen talks to. See [ExamEngine].
final examEngineProvider = Provider<ExamEngine>(
  (ref) => ExamEngine(
    ref.watch(examRepositoryProvider),
    ref.watch(offlineExamProvider),
  ),
);

/// Papers sat offline that the server has not acknowledged yet, newest first.
///
/// These are prepended to the history and to home's recent marks, because a
/// student who has just finished a paper on a bus expects to see it. They carry
/// a `local-` id, so tapping one opens the copy on the phone rather than asking
/// the server for a session it does not have yet.
final pendingOfflineSessionsProvider = Provider<List<SessionSummary>>((ref) {
  // Watching the sync state is what makes this recompute: the queue only ever
  // changes when something is filed or flushed, and both move that state.
  ref.watch(offlineSyncProvider);
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  if (userId == null) return const [];

  final pending = ref
      .watch(offlineStoreProvider)
      .outbox(userId)
      .map((attempt) => attempt.summary)
      .toList()
    ..sort((a, b) =>
        (b.submittedAt ?? DateTime(0)).compareTo(a.submittedAt ?? DateTime(0)));
  return pending;
});

/// An unfinished offline paper, if there is one, for home's resume card.
final openOfflineSessionProvider = Provider<SessionSummary?>((ref) {
  ref.watch(offlineSyncProvider);
  final open = ref.watch(offlineExamProvider).openSessions()
    ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  for (final session in open) {
    if (session.remainingSeconds <= 0) continue;
    return SessionSummary(
      id: session.id,
      subjectCode: session.subjectCode,
      status: 'in_progress',
      totalQuestions: session.questions.length,
      startedAt: session.startedAt,
    );
  }
  return null;
});

/// Whether a given subject can be practised with no connection.
final isDownloadedProvider = Provider.family<bool, String>(
  (ref, subjectId) => ref.watch(banksProvider).isDownloaded(subjectId),
);

@immutable
class BankLibrary {
  final List<BankMeta> banks;

  /// Subjects with a download or a removal in flight.
  final Set<String> busy;

  /// The last failure per subject, cleared when that subject is retried.
  final Map<String, String> errors;

  const BankLibrary({
    this.banks = const [],
    this.busy = const {},
    this.errors = const {},
  });

  bool isDownloaded(String subjectId) =>
      banks.any((b) => b.subjectId == subjectId);

  BankMeta? metaFor(String subjectId) {
    for (final bank in banks) {
      if (bank.subjectId == subjectId) return bank;
    }
    return null;
  }

  bool isBusy(String subjectId) => busy.contains(subjectId);

  int get totalBytes => banks.fold(0, (sum, b) => sum + b.bytes);

  String get totalSizeLabel {
    final bytes = totalBytes;
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).round()} KB';
  }

  BankLibrary copyWith({
    List<BankMeta>? banks,
    Set<String>? busy,
    Map<String, String>? errors,
  }) =>
      BankLibrary(
        banks: banks ?? this.banks,
        busy: busy ?? this.busy,
        errors: errors ?? this.errors,
      );
}

/// The downloaded banks, and the work of getting them there.
class BanksNotifier extends Notifier<BankLibrary> {
  @override
  BankLibrary build() =>
      BankLibrary(banks: ref.watch(offlineStoreProvider).banks());

  OfflineStore get _store => ref.read(offlineStoreProvider);

  void _reload() => state = state.copyWith(banks: _store.banks());

  void _setBusy(String subjectId, bool busy) {
    final next = {...state.busy};
    busy ? next.add(subjectId) : next.remove(subjectId);
    state = state.copyWith(busy: next);
  }

  void _setError(String subjectId, String? message) {
    final next = {...state.errors};
    message == null ? next.remove(subjectId) : next[subjectId] = message;
    state = state.copyWith(errors: next);
  }

  /// Fetch a subject's whole bank and keep it.
  ///
  /// Returns true if the phone ends up with a usable copy - including the case
  /// where it already had the current one, since "nothing to do" is a success
  /// from the student's point of view, not a failure.
  Future<bool> download(String subjectId) async {
    if (state.isBusy(subjectId)) return false;
    _setBusy(subjectId, true);
    _setError(subjectId, null);

    try {
      final repository = ref.read(subjectRepositoryProvider);
      final existing = _store.bankMeta(subjectId);

      // Ask what version the server has before pulling megabytes down a
      // connection the student is probably paying for by the megabyte.
      if (existing != null) {
        final stamp = await repository.questionBankStamp(subjectId);
        if (stamp.version == existing.version) {
          _reload();
          return true;
        }
      }

      final bank = await repository.questionBank(subjectId);
      if (bank.questions.isEmpty) {
        _setError(subjectId, 'This subject has no questions yet.');
        return false;
      }
      await _store.writeBank(bank);
      _reload();
      return true;
    } on ApiException catch (error) {
      _setError(subjectId, error.message);
      return false;
    } catch (error) {
      debugPrint('BanksNotifier: download failed for $subjectId - $error');
      _setError(subjectId, 'Could not save the download. Check your storage.');
      return false;
    } finally {
      _setBusy(subjectId, false);
    }
  }

  Future<void> remove(String subjectId) async {
    if (state.isBusy(subjectId)) return;
    _setBusy(subjectId, true);
    try {
      await _store.removeBank(subjectId);
      _setError(subjectId, null);
      _reload();
    } finally {
      _setBusy(subjectId, false);
    }
  }

  Future<void> removeAll() async {
    await _store.clearBanks();
    state = const BankLibrary();
  }

  /// Re-check every downloaded bank against the server, pulling only the ones
  /// that have actually changed.
  Future<void> refreshAll() async {
    for (final bank in [...state.banks]) {
      await download(bank.subjectId);
    }
  }
}

final banksProvider =
    NotifierProvider<BanksNotifier, BankLibrary>(BanksNotifier.new);
