import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/exam.dart';
import '../models/subject.dart';
import 'api_providers.dart';
import 'auth_provider.dart';
import 'cached_provider.dart';
import '../offline/offline_providers.dart';
import '../offline/session_replica.dart';
import '../theme/subject_palette.dart';

/// The three lists the app opens with, all cache-first.
///
/// Each one is keyed by the signed-in user, so two accounts on one phone never
/// see each other's data, and each survives a cold start with no connection:
/// the last copy paints on the first frame and the network corrects it behind.
///
/// The leaderboard is deliberately *not* cached. It is the one list whose whole
/// value is being current — a stale ranking is not a slightly-old ranking, it
/// is a wrong one.

class SubjectsNotifier extends CachedNotifier<List<Subject>> {
  @override
  String get key =>
      'subjects:${ref.watch(authProvider.select((s) => s.user?.id))}';

  @override
  Future<List<Subject>> fetch() => ref.read(subjectRepositoryProvider).list();

  @override
  List<Subject> decode(Object? raw) => (raw as List<dynamic>)
      .map((e) => Subject.fromJson(e as Map<String, dynamic>))
      .toList();

  @override
  Object? encode(List<Subject> value) => value.map((s) => s.toJson()).toList();
}

/// The phone's copy of the student's exam history (see [SessionReplica]).
final sessionReplicaProvider = Provider<SessionReplica>(
  (ref) => SessionReplica(ref.watch(offlineStoreProvider).db),
);

/// The student's exams, read from the phone's own database.
///
/// Offline-first: whatever is on the phone shows at once, then a pull fetches
/// anything new behind it. Only the very first open on a phone waits for the
/// server, because there is nothing local to show yet. Everything is local,
/// so there are no pages to load.
class SessionsNotifier extends AsyncNotifier<Cached<List<SessionSummary>>> {
  static const pageSize = 20;

  bool get hasMore => false;
  bool get isLoadingMore => false;
  Future<void> loadMore() async {}

  Future<void>? _inFlight;

  String? get _userId => ref.read(authProvider).user?.id;

  @override
  Future<Cached<List<SessionSummary>>> build() async {
    final userId = ref.watch(authProvider.select((s) => s.user?.id));
    if (userId == null) return const Cached(value: []);
    final replica = ref.read(sessionReplicaProvider);
    if (!await replica.hasPulled(userId)) {
      await replica.pull(userId, ref.read(examRepositoryProvider));
    } else {
      // Show the local copy now; fetch changes behind it.
      Future.microtask(refresh);
    }
    return Cached(value: await replica.all(userId));
  }

  /// Pull changes from the server into the phone's copy. With no
  /// connection it quietly keeps what's there.
  Future<void> refresh() =>
      _inFlight ??= _refresh().whenComplete(() => _inFlight = null);

  Future<void> _refresh() async {
    final userId = _userId;
    if (userId == null) return;
    final replica = ref.read(sessionReplicaProvider);
    try {
      await replica.pull(userId, ref.read(examRepositoryProvider));
    } catch (_) {
      if (state.hasValue) return;
      rethrow;
    }
    state = AsyncData(Cached(value: await replica.all(userId)));
  }
}

/// Totals worked out on the phone from the local history, so they match it
/// exactly and work offline.
class StatsNotifier extends AsyncNotifier<Cached<StudentStats>> {
  @override
  Future<Cached<StudentStats>> build() async {
    final sessions = await ref.watch(sessionsProvider.future);
    return Cached(value: SessionReplica.statsFrom(sessions.value));
  }

  Future<void> refresh() => ref.read(sessionsProvider.notifier).refresh();
}

final subjectsProvider =
    AsyncNotifierProvider<SubjectsNotifier, Cached<List<Subject>>>(
  SubjectsNotifier.new,
);

final sessionsProvider =
    AsyncNotifierProvider<SessionsNotifier, Cached<List<SessionSummary>>>(
  SessionsNotifier.new,
);

/// One subject's exams, page by page, for History's subject filter. Not
/// cached: it is opened on demand and the full list above already is.
class SubjectHistory {
  const SubjectHistory(this.sessions, {required this.hasMore});

  final List<SessionSummary> sessions;
  final bool hasMore;
}

class SubjectHistoryNotifier
    extends FamilyAsyncNotifier<SubjectHistory, String> {
  @override
  Future<SubjectHistory> build(String subjectCode) async {
    final all = await ref.watch(sessionsProvider.future);
    final code = subjectCode.toUpperCase();
    return SubjectHistory(
      [
        for (final s in all.value)
          if (s.subjectCode.toUpperCase() == code) s,
      ],
      hasMore: false,
    );
  }

  /// Everything is local already.
  Future<void> loadMore() async {}
}

final subjectHistoryProvider = AsyncNotifierProvider.family<
    SubjectHistoryNotifier, SubjectHistory, String>(SubjectHistoryNotifier.new);

final statsProvider =
    AsyncNotifierProvider<StatsNotifier, Cached<StudentStats>>(
  StatsNotifier.new,
);

/// Topics in a subject, fetched when the start sheet opens.
///
/// Not cached: it is a handful of rows, it is only requested on demand, and it
/// changes the moment questions are published — a stale topic list would offer
/// a topic with nothing behind it.
final subjectTopicsProvider =
    FutureProvider.family<List<SubjectTopic>, String>((ref, subjectId) {
  return ref.watch(subjectRepositoryProvider).topics(subjectId);
});

/// Live only. See the note above on why this one is not cached.
final leaderboardProvider =
    FutureProvider.family<List<LeaderboardEntry>, String>((ref, subjectId) {
  return ref.watch(subjectRepositoryProvider).leaderboard(subjectId);
});

/// Colours for the student's own subjects, separated so no two of them match.
///
/// Derived from the enrolled list rather than computed per widget, so a
/// subject is the same colour on home, in Practice and on the setup screen.
/// Before the list arrives — and for any code not in it — lookups fall back to
/// the plain hash in [subjectTint].
final subjectTintsProvider = Provider<SubjectTints>((ref) {
  // The pinned ones, not the catalogue. Resolving against all twenty
  // departments exhausts the eight colours and hands the leftovers back to the
  // hash, which is how the first version of this still showed MTH and STA in
  // the same blue: the two that mattered were both leftovers.
  final pinned = ref.watch(authProvider.select((s) => s.user?.pinnedSubjects));
  final catalogue = ref.watch(subjectsProvider).valueOrNull?.value;
  if (pinned == null || pinned.isEmpty || catalogue == null) {
    return SubjectTints.unresolved;
  }
  return SubjectTints.forCodes(
    catalogue.where((s) => pinned.contains(s.id)).map((s) => s.code),
  );
});
