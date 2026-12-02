import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// A disk cache for GET responses, read stale-first.
///
/// ## Why this exists
///
/// Every list in the app went straight to the network and showed a spinner
/// until it answered. On the connections this app is built for that is a
/// several-second wait on every single launch, and with no connection at all
/// it is a spinner forever — the student cannot even see which subjects they
/// picked, let alone that they have a streak.
///
/// The rule here is **stale-while-revalidate**: whatever was last seen is
/// handed back immediately, and the network request runs behind it. A screen
/// therefore paints real content on the first frame and quietly corrects
/// itself a moment later. Loading states become rare enough to be interesting.
///
/// ## Why files rather than SharedPreferences
///
/// A session list is tens of kilobytes of JSON. SharedPreferences loads its
/// whole store into memory on the platform thread at startup, so parking
/// payloads there makes cold start slower — which is the exact thing this is
/// meant to fix.
///
/// ## What is not cached
///
/// Only GETs, and only the ones a caller opts in for. Nothing about a running
/// exam is cached: a stale question list or a stale timer is worse than a
/// spinner, and answers are written, not read.
class ResponseCache {
  ResponseCache._(this._dir);

  final Directory _dir;

  /// Everything read this session, so a second screen asking for the same list
  /// does not touch the disk again.
  final Map<String, _Entry> _memory = {};

  static ResponseCache? _instance;

  static Future<ResponseCache> create() async {
    if (_instance != null) return _instance!;
    final support = await getApplicationSupportDirectory();
    final dir = Directory('${support.path}/response_cache');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return _instance = ResponseCache._(dir);
  }

  /// How long an entry is considered current. Past this it is still served —
  /// that is the point — but the caller is told it is stale so it can decide
  /// whether to show a refreshing indicator.
  static const defaultTtl = Duration(minutes: 5);

  File _fileFor(String key) {
    // Keys are endpoint paths with slashes and query strings in them, so they
    // are hashed rather than used as filenames directly.
    final safe = base64Url.encode(utf8.encode(key)).replaceAll('=', '');
    return File('${_dir.path}/$safe.json');
  }

  /// The last stored value for [key], or null if nothing was ever stored.
  CachedValue? read(String key) {
    final cached = _memory[key];
    if (cached != null) return cached.toValue();

    final file = _fileFor(key);
    if (!file.existsSync()) return null;
    try {
      final raw = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final entry = _Entry(
        data: raw['data'],
        storedAt: DateTime.fromMillisecondsSinceEpoch(raw['at'] as int),
      );
      _memory[key] = entry;
      return entry.toValue();
    } catch (error) {
      // A truncated or half-written file must never take a screen down; the
      // worst case is one uncached load.
      debugPrint('ResponseCache: dropping unreadable entry for $key — $error');
      unawaited(file.delete().catchError((_) => file));
      return null;
    }
  }

  Future<void> write(String key, Object? data) async {
    final entry = _Entry(data: data, storedAt: DateTime.now());
    _memory[key] = entry;
    try {
      await _fileFor(key).writeAsString(
        jsonEncode({'at': entry.storedAt.millisecondsSinceEpoch, 'data': data}),
      );
    } catch (error) {
      debugPrint('ResponseCache: could not persist $key — $error');
    }
  }

  Future<void> remove(String key) async {
    _memory.remove(key);
    final file = _fileFor(key);
    if (file.existsSync()) await file.delete();
  }

  /// Wipe everything. Called on sign-out: one student's history must never be
  /// visible to the next person who signs in on the same phone.
  Future<void> clear() async {
    _memory.clear();
    if (_dir.existsSync()) {
      await _dir.delete(recursive: true);
      await _dir.create(recursive: true);
    }
  }
}

class CachedValue {
  final Object? data;
  final DateTime storedAt;
  final bool isStale;

  const CachedValue({
    required this.data,
    required this.storedAt,
    required this.isStale,
  });
}

class _Entry {
  final Object? data;
  final DateTime storedAt;

  const _Entry({required this.data, required this.storedAt});

  CachedValue toValue() => CachedValue(
        data: data,
        storedAt: storedAt,
        isStale: DateTime.now().difference(storedAt) > ResponseCache.defaultTtl,
      );
}
