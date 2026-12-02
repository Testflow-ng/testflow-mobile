import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_exception.dart';
import '../providers/api_providers.dart';
import '../providers/auth_provider.dart';
import '../providers/data_providers.dart';
import 'bank.dart';
import 'offline_providers.dart';

@immutable
class SyncState {
  /// Papers sat offline and not yet acknowledged by the server.
  final int pending;

  final bool isSyncing;
  final DateTime? lastSyncedAt;

  /// Why the last flush stopped. Null while things are working, which is the
  /// normal state - this is only surfaced on the downloads screen.
  final String? lastError;

  const SyncState({
    this.pending = 0,
    this.isSyncing = false,
    this.lastSyncedAt,
    this.lastError,
  });

  bool get hasPending => pending > 0;

  SyncState copyWith({
    int? pending,
    bool? isSyncing,
    DateTime? lastSyncedAt,
    String? lastError,
    bool clearError = false,
  }) =>
      SyncState(
        pending: pending ?? this.pending,
        isSyncing: isSyncing ?? this.isSyncing,
        lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
        lastError: clearError ? null : (lastError ?? this.lastError),
      );
}

/// Gets work done offline back onto the student's account.
///
/// ## The contract
///
/// A paper sat with no connection is in the outbox from the moment it is
/// submitted, on disk, and it stays there until the server has acknowledged it
/// by id. Nothing else about offline mode is allowed to lose data: the bank can
/// be re-downloaded and an unfinished paper is only practice, but an attempt
/// the student actually sat exists nowhere else.
///
/// ## When it runs
///
/// Four triggers, deliberately overlapping, because each one alone has a hole:
///
/// * **A connection appearing.** The main one, and the reason
///   `connectivity_plus` is a dependency - waiting for the student to open a
///   screen would mean their score lands minutes after they walked into wifi.
/// * **App launch and foreground.** Covers the case where the connection came
///   back while the app was closed, which the stream never sees.
/// * **Straight after an offline submission**, in case there was a connection
///   all along and the failure was the server, not the network.
/// * **The downloads screen**, as an explicit retry the student can reach for.
///
/// ## Why the queue is drained in order and what stops it
///
/// Oldest first, so a history that lands over several flushes still reads in
/// the right sequence. A network failure stops the drain - the rest will fail
/// the same way, and hammering a dead connection wastes battery. A 401 stops
/// it too, since the answer is to sign in, not to retry. Anything the server
/// rejects outright is dropped rather than retried forever: a paper whose
/// questions have all been deleted can never be accepted, and leaving it at the
/// head of the queue would block every paper behind it.
class OfflineSyncNotifier extends Notifier<SyncState> {
  StreamSubscription<List<ConnectivityResult>>? _connectivity;
  Timer? _every;
  Future<void>? _inFlight;

  /// How often to try again while the app is open, on top of the
  /// connection and launch triggers.
  static const retryEvery = Duration(minutes: 5);

  @override
  SyncState build() {
    // Rebuild when the account changes: one student's outbox must never flush
    // onto another's session.
    ref.watch(authProvider.select((s) => s.user?.id));

    _connectivity = Connectivity().onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online) sync();
    });
    _every = Timer.periodic(retryEvery, (_) => sync());
    ref.onDispose(() {
      _connectivity?.cancel();
      _every?.cancel();
    });

    // The count is read straight off disk so the badge is right on the first
    // frame, before any network work happens.
    return SyncState(pending: _pendingAttempts().length);
  }

  String? get _userId => ref.read(authProvider).user?.id;

  List<OfflineAttempt> _pendingAttempts() {
    final userId = _userId;
    if (userId == null) return const [];
    return ref.read(offlineStoreProvider).outbox(userId);
  }

  /// Re-read the queue length from disk. Called after a paper is filed.
  void refreshPending() {
    state = state.copyWith(pending: _pendingAttempts().length);
  }

  /// Send the outbox, then pull anything new into the phone's copy.
  Future<void> sync() async {
    await flush();
    if (_userId == null) return;
    try {
      await ref.read(sessionsProvider.notifier).refresh();
    } catch (_) {
      // Offline: the local copy stays as it is.
    }
  }

  /// Push everything waiting. Safe to call from anywhere, as often as you like:
  /// concurrent callers join the flush already running rather than starting a
  /// second one that would race it.
  Future<void> flush() {
    return _inFlight ??= _flush().whenComplete(() => _inFlight = null);
  }

  Future<void> _flush() async {
    final userId = _userId;
    if (userId == null) return;

    final store = ref.read(offlineStoreProvider);
    final queue = store.outbox(userId);
    if (queue.isEmpty) {
      state = state.copyWith(pending: 0, clearError: true);
      return;
    }

    state = state.copyWith(
      isSyncing: true,
      pending: queue.length,
      clearError: true,
    );

    final repository = ref.read(examRepositoryProvider);
    var sent = 0;
    String? stoppedBecause;

    for (final attempt in queue) {
      try {
        await repository.syncOfflineAttempt(attempt);
        await store.archive(userId, attempt);
        sent++;
      } on ApiException catch (error) {
        if (error.isNetwork) {
          stoppedBecause = 'No connection. Your papers are safe and will go up '
              'the moment you are back online.';
          break;
        }
        if (error.isUnauthenticated) {
          stoppedBecause =
              'Sign in again to upload the papers you took offline.';
          break;
        }
        if (error.status == 408 || error.status == 429) {
          // Busy or slow, not a refusal: try again later.
          await store.markAttemptFailed(userId, attempt.clientId);
          stoppedBecause = 'The server is busy. It will try again shortly.';
          break;
        }
        if (error.status >= 400 && error.status < 500) {
          // The server will never accept this one - the questions were
          // retired, or the body is malformed. Filing it as sent stops it
          // blocking everything behind it.
          debugPrint(
              'OfflineSync: dropping ${attempt.clientId} - ${error.message}');
          await store.archive(userId, attempt);
          stoppedBecause = error.message;
          continue;
        }
        await store.markAttemptFailed(userId, attempt.clientId);
        stoppedBecause =
            'The server could not take that paper yet. It will try '
            'again shortly.';
        break;
      } catch (error) {
        await store.markAttemptFailed(userId, attempt.clientId);
        stoppedBecause = 'Could not upload right now. It will try again.';
        debugPrint('OfflineSync: unexpected failure - $error');
        break;
      }
    }

    final remaining = store.outbox(userId).length;
    state = SyncState(
      pending: remaining,
      isSyncing: false,
      lastSyncedAt: sent > 0 ? DateTime.now() : state.lastSyncedAt,
      lastError: remaining == 0 ? null : stoppedBecause,
    );

    if (sent > 0) {
      // The attempts are now real sessions on the server, so the lists that
      // show them have to be told. Failures here are ignored: the sync itself
      // succeeded, and a stale list corrects on the next pull.
      unawaited(
        ref.read(sessionsProvider.notifier).refresh().catchError((_) {}),
      );
    }
  }
}

final offlineSyncProvider =
    NotifierProvider<OfflineSyncNotifier, SyncState>(OfflineSyncNotifier.new);
