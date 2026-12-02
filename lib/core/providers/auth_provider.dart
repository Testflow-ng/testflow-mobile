import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/api_exception.dart';
import '../auth/google_auth.dart';
import '../models/user.dart';
import '../offline/offline_providers.dart';
import 'api_providers.dart';
import 'app_providers.dart';
import 'cached_provider.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final User? user;
  final bool needsUsername;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.needsUsername = false,
  });

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isVerified => user?.isEmailVerified ?? false;

  AuthState copyWith({AuthStatus? status, User? user, bool? needsUsername}) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      needsUsername: needsUsername ?? this.needsUsername,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  static const _keyIsGuest = 'is_guest';
  static const _keyCachedUser = 'cached_user';

  @override
  AuthState build() => const AuthState();

  void _cacheUser(Map<String, dynamic> json) {
    ref
        .read(sharedPreferencesProvider)
        .setString(_keyCachedUser, jsonEncode(json));
  }

  User? _readCachedUser() {
    final raw = ref.read(sharedPreferencesProvider).getString(_keyCachedUser);
    if (raw == null) return null;
    try {
      return User.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Resolves the session instantly from local state; the network is only
  /// awaited when cookies exist but no profile has been cached yet.
  Future<void> bootstrap() async {
    final prefs = ref.read(sharedPreferencesProvider);
    // Guest mode was removed; a phone that was in it starts signed out.
    if (prefs.containsKey(_keyIsGuest)) await prefs.remove(_keyIsGuest);

    final hasSession = await ref.read(apiClientProvider).hasSession();
    if (!hasSession) {
      state = const AuthState(status: AuthStatus.unauthenticated);
      return;
    }

    final cached = _readCachedUser();
    if (cached != null) {
      state = AuthState(
        status: AuthStatus.authenticated,
        user: cached,
        needsUsername: cached.username == null || cached.username!.isEmpty,
      );
      // Revalidate against the server without blocking startup.
      Future(refreshMe).ignore();
      return;
    }

    try {
      final me = await ref.read(authRepositoryProvider).me();
      state = AuthState(
        status: AuthStatus.authenticated,
        user: me.user,
        needsUsername: me.needsUsername,
      );
    } catch (_) {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  void _setAuthenticated(User user, {bool? needsUsername}) {
    _cacheUser(user.toJson());
    state = AuthState(
      status: AuthStatus.authenticated,
      user: user,
      needsUsername:
          needsUsername ?? (user.username == null || user.username!.isEmpty),
    );
  }

  Future<void> login({required String email, required String password}) async {
    final user = await ref
        .read(authRepositoryProvider)
        .login(email: email, password: password);
    _setAuthenticated(user);
  }

  /// Sign in with the Google account picked on the phone. Returns false if the
  /// student closed Google's sheet. A new account has no username yet, so
  /// `needsUsername` sends it to the username screen next.
  Future<bool> signInWithGoogle() async {
    final idToken = await GoogleAuth.idToken();
    if (idToken == null) return false;
    final user = await ref.read(authRepositoryProvider).googleSignIn(idToken);
    _setAuthenticated(user);
    return true;
  }

  /// Sign up, then sign in, then claim the username if one was given.
  ///
  /// `POST /api/auth/register` validates its body with a **strict** zod schema
  /// accepting only `fullName`, `email`, `password` and `confirmPassword`, so
  /// the username goes through its own endpoint (`PATCH /api/auth/username`),
  /// which needs a session and can only run after the login below. The sign-up
  /// form no longer asks for one: without it `needsUsername` stays true and the
  /// username screen asks next, the same path Google sign-up takes.
  Future<void> register({
    required String fullName,
    String? username,
    required String email,
    required String password,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    await repo.register(
      fullName: fullName,
      email: email,
      password: password,
    );
    // Registration does not set auth cookies; sign in right after.
    await login(email: email, password: password);

    // The account exists and the student is signed in by this point, so a
    // failure here must not read as a failed signup. It leaves `needsUsername`
    // true, and the username-setup screen picks it up.
    if (username == null || username.isEmpty) return;
    try {
      await setUsername(username);
    } on ApiException {
      // Taken, or malformed — the setup screen will ask again.
    }
  }

  Future<void> refreshMe() async {
    if (!state.isAuthenticated) return;
    try {
      final me = await ref.read(authRepositoryProvider).me();
      _setAuthenticated(me.user, needsUsername: me.needsUsername);
    } on ApiException catch (e) {
      if (e.isUnauthenticated) {
        ref.read(sharedPreferencesProvider).remove(_keyCachedUser);
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    } catch (_) {
      // Network hiccup: keep the cached session.
    }
  }

  Future<void> setUsername(String username) async {
    final user = await ref.read(authRepositoryProvider).setUsername(username);
    _setAuthenticated(user, needsUsername: false);
  }

  /// Pin or unpin a subject, optimistically.
  ///
  /// The old path did `POST /pin` and then a whole `GET /me` before the star
  /// changed, so on a slow connection the tap did nothing visible for seconds
  /// and read as broken. Now the icon flips on the frame of the tap, the
  /// server's own response is the authority when it lands, and a failure puts
  /// it back — which is also why this throws rather than swallowing: the caller
  /// has to be able to tell the student it did not stick.
  Future<void> togglePinnedSubject(String subjectId) async {
    final user = state.user;
    if (user == null) return;

    final before = List<String>.from(user.pinnedSubjects);
    final optimistic = before.contains(subjectId)
        ? (List<String>.from(before)..remove(subjectId))
        : ([...before, subjectId]);
    state = state.copyWith(user: user.copyWith(pinnedSubjects: optimistic));

    try {
      final confirmed =
          await ref.read(subjectRepositoryProvider).togglePin(subjectId);
      state = state.copyWith(user: user.copyWith(pinnedSubjects: confirmed));
      _cacheUser(state.user!.toJson());
    } catch (_) {
      state = state.copyWith(user: user.copyWith(pinnedSubjects: before));
      rethrow;
    }
  }

  Future<void> updateProfile({
    String? fullName,
    bool? showOnLeaderboard,
  }) async {
    final user = await ref.read(authRepositoryProvider).updateProfile(
          fullName: fullName,
          showOnLeaderboard: showOnLeaderboard,
        );
    _setAuthenticated(user, needsUsername: state.needsUsername);
  }

  Future<void> uploadAvatar(String path) async {
    final user = await ref.read(authRepositoryProvider).uploadAvatar(path);
    _setAuthenticated(user, needsUsername: state.needsUsername);
  }

  Future<void> removeAvatar() async {
    final user = await ref.read(authRepositoryProvider).deleteAvatar();
    _setAuthenticated(user, needsUsername: state.needsUsername);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await ref.read(authRepositoryProvider).changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
        );
    await ref.read(sharedPreferencesProvider).remove(_keyCachedUser);
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Delete the account and clear everything on the device.
  ///
  /// The local wipe is the same one sign-out performs — the point is that
  /// nothing of this account survives on the phone either way.
  Future<void> deleteAccount({String? password, String? googleIdToken}) async {
    await ref
        .read(authRepositoryProvider)
        .deleteAccount(password: password, googleIdToken: googleIdToken);
    await GoogleAuth.signOut();
    await ref.read(responseCacheProvider).clear();
    // No account left to sync to, so the downloads queue goes with it.
    final userId = state.user?.id;
    if (userId != null) {
      await ref.read(offlineStoreProvider).clearUser(userId);
    }
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_keyCachedUser);
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> signOut() async {
    // Every cached list is per-user, but wiping on the way out is the
    // guarantee: nothing of one account can survive into the next sign-in on
    // a shared phone.
    await ref.read(responseCacheProvider).clear();
    // Unfinished offline papers only. Anything already sat stays queued under
    // this user's id and goes up when they sign back in - see OfflineStore.
    final userId = state.user?.id;
    if (userId != null) {
      await ref.read(offlineStoreProvider).clearLive(userId);
    }
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_keyCachedUser);
    try {
      await ref.read(authRepositoryProvider).logout();
    } catch (_) {
      // Even if the server call fails, cookies are cleared locally.
    }
    await GoogleAuth.signOut();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
