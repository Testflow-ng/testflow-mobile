import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/response_cache.dart';

/// A list that came from cache, from the network, or from both.
///
/// The distinction matters to the UI: a screen showing cached rows while a
/// request is in flight should say so quietly rather than either lying about
/// being current or throwing the content away for a spinner.
@immutable
class Cached<T> {
  final T value;

  /// True while the network request behind this value is still running.
  final bool isRevalidating;

  /// When the value was stored. Null when it came straight from the network.
  final DateTime? cachedAt;

  /// Set when revalidation failed and [value] is the last good copy. The
  /// screen stays usable and can mention that it is showing older data.
  final Object? revalidationError;

  const Cached({
    required this.value,
    this.isRevalidating = false,
    this.cachedAt,
    this.revalidationError,
  });

  bool get isFromCache => cachedAt != null;

  Cached<T> copyWith({
    T? value,
    bool? isRevalidating,
    DateTime? cachedAt,
    Object? revalidationError,
    bool clearCachedAt = false,
    bool clearError = false,
  }) =>
      Cached(
        value: value ?? this.value,
        isRevalidating: isRevalidating ?? this.isRevalidating,
        cachedAt: clearCachedAt ? null : (cachedAt ?? this.cachedAt),
        revalidationError:
            clearError ? null : (revalidationError ?? this.revalidationError),
      );
}

/// Base for a provider that serves cache first and revalidates behind it.
///
/// Subclasses supply three things: a cache [key], how to [fetch] from the
/// network, and how to [decode] whatever was stored. Everything else — the
/// first-frame read, the background request, writing back, and not stampeding
/// the network when several screens want the same list — is handled here.
///
/// The shape deliberately mirrors what a screen needs rather than what HTTP
/// does. `AsyncValue.loading` only ever appears when there is genuinely
/// nothing to show; once anything has been seen, the state goes straight to
/// data and carries `isRevalidating` instead.
abstract class CachedNotifier<T> extends AsyncNotifier<Cached<T>> {
  /// Cache key. Include anything the response varies by — the user id, a
  /// subject id — or two accounts on one phone will read each other's data.
  String get key;

  /// The network call.
  Future<T> fetch();

  /// Rebuilds [T] from the JSON that was stored.
  T decode(Object? raw);

  /// Turns [T] into something `jsonEncode` accepts.
  Object? encode(T value);

  ResponseCache get cache => ref.read(responseCacheProvider);

  Future<void>? _inFlight;

  @override
  FutureOr<Cached<T>> build() async {
    final hit = cache.read(key);

    if (hit != null) {
      try {
        final value = decode(hit.data);
        // Paint immediately, then revalidate behind it. Only refetch if the
        // entry has actually aged out — a tab switch should not fire a request.
        if (hit.isStale) {
          unawaited(_revalidate());
          return Cached(
            value: value,
            cachedAt: hit.storedAt,
            isRevalidating: true,
          );
        }
        return Cached(value: value, cachedAt: hit.storedAt);
      } catch (error) {
        // The model changed shape since this was written. Drop it and fetch.
        debugPrint('CachedNotifier: stale schema for $key — $error');
        await cache.remove(key);
      }
    }

    final fresh = await fetch();
    await cache.write(key, encode(fresh));
    return Cached(value: fresh);
  }

  /// Fetch behind whatever is on screen. Errors are attached to the state, not
  /// thrown: the student keeps the rows they already have.
  Future<void> _revalidate() async {
    // One request even if three widgets ask at once.
    if (_inFlight != null) return _inFlight;
    final call = () async {
      try {
        final fresh = await fetch();
        await cache.write(key, encode(fresh));
        state = AsyncData(Cached(value: fresh));
      } catch (error) {
        final current = state.valueOrNull;
        if (current != null) {
          state = AsyncData(
            current.copyWith(isRevalidating: false, revalidationError: error),
          );
        }
      } finally {
        _inFlight = null;
      }
    }();
    return _inFlight = call;
  }

  /// Pull-to-refresh. Unlike [_revalidate] this always goes to the network and
  /// surfaces failure, because the student explicitly asked.
  Future<void> refresh() async {
    final current = state.valueOrNull;
    if (current != null) {
      state =
          AsyncData(current.copyWith(isRevalidating: true, clearError: true));
    }
    try {
      final fresh = await fetch();
      await cache.write(key, encode(fresh));
      state = AsyncData(Cached(value: fresh));
    } catch (error, stack) {
      if (current != null) {
        state = AsyncData(
          current.copyWith(isRevalidating: false, revalidationError: error),
        );
      } else {
        state = AsyncError(error, stack);
      }
    }
  }
}

/// Set once at startup, next to the other singletons.
final responseCacheProvider = Provider<ResponseCache>(
  (ref) => throw UnimplementedError('responseCacheProvider must be overridden'),
);
