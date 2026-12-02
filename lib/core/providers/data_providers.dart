import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/exam.dart';
import '../models/subject.dart';
import 'api_providers.dart';
import 'auth_provider.dart';
import 'cached_provider.dart';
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

/// Attempts, cache-first and paginated.
///
/// Only the first page is cached. Later pages are cheap to re-fetch, they are
/// only reachable after a deliberate scroll, and caching the tail of a list
/// that grows from the head means constantly rewriting entries that are about
/// to shift — the first page is the one that has to paint instantly.
class SessionsNotifier extends CachedNotifier<List<SessionSummary>> {
  static const pageSize = 20;

  @override
  String get key =>
      'sessions:${ref.watch(authProvider.select((s) => s.user?.id))}';

  bool _hasMore = true;
  bool _loadingMore = false;
  int _page = 1;

  /// Whether a further page exists. False while nothing has loaded yet.
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _loadingMore;

  @override
  Future<List<SessionSummary>> fetch() async {
    final first = await ref
        .read(examRepositoryProvider)
        .listSessions(page: 1, limit: pageSize);
    _page = 1;
    _hasMore = first.hasMore;
    return first.sessions;
  }

  /// Appends the next page. Safe to call repeatedly from a scroll listener —
  /// it is a no-op while one is already in flight or the end has been reached.
  Future<void> loadMore() async {
    if (_loadingMore || !_hasMore) return;
    final current = state.valueOrNull;
    if (current == null) return;

    _loadingMore = true;
    // Rebuild so the list can show its footer spinner.
    state = AsyncData(current.copyWith());

    try {
      final next = await ref
          .read(examRepositoryProvider)
          .listSessions(page: _page + 1, limit: pageSize);
      _page += 1;
      _hasMore = next.hasMore;
      state = AsyncData(
        current.copyWith(value: [...current.value, ...next.sessions]),
      );
    } catch (_) {
      // Leave the list as it is; the footer stops and the student can scroll
      // again to retry. A failed page must not discard the pages above it.
      _hasMore = true;
    } finally {
      _loadingMore = false;
      final latest = state.valueOrNull;
      if (latest != null) state = AsyncData(latest.copyWith());
    }
  }

  @override
  List<SessionSummary> decode(Object? raw) => (raw as List<dynamic>)
      .map((e) => SessionSummary.fromJson(e as Map<String, dynamic>))
      .toList();

  @override
  Object? encode(List<SessionSummary> value) =>
      // Only the first page goes to disk. See the note on the class.
      value.take(pageSize).map((s) => s.toJson()).toList();
}

class StatsNotifier extends CachedNotifier<StudentStats> {
  @override
  String get key =>
      'stats:${ref.watch(authProvider.select((s) => s.user?.id))}';

  @override
  Future<StudentStats> fetch() => ref.read(examRepositoryProvider).getStats();

  @override
  StudentStats decode(Object? raw) =>
      StudentStats.fromJson(raw as Map<String, dynamic>);

  @override
  Object? encode(StudentStats value) => value.toJson();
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
  int _page = 1;
  bool _loadingMore = false;

  @override
  Future<SubjectHistory> build(String subjectCode) async {
    _page = 1;
    final first = await ref.read(examRepositoryProvider).listSessions(
          page: 1,
          limit: SessionsNotifier.pageSize,
          subject: subjectCode,
        );
    return SubjectHistory(first.sessions, hasMore: first.hasMore);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (_loadingMore || current == null || !current.hasMore) return;
    _loadingMore = true;
    try {
      final next = await ref.read(examRepositoryProvider).listSessions(
            page: _page + 1,
            limit: SessionsNotifier.pageSize,
            subject: arg,
          );
      _page += 1;
      state = AsyncData(
        SubjectHistory(
          [...current.sessions, ...next.sessions],
          hasMore: next.hasMore,
        ),
      );
    } catch (_) {
      // Keep what is shown; scrolling again retries.
    } finally {
      _loadingMore = false;
    }
  }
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
