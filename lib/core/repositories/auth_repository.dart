import 'package:dio/dio.dart';

import '../api/api_client.dart';
import '../models/user.dart';

class MeResponse {
  final User user;
  final bool needsUsername;

  const MeResponse({required this.user, required this.needsUsername});
}

class AuthRepository {
  final ApiClient _client;

  const AuthRepository(this._client);

  /// The register endpoint validates with a strict zod schema: any key beyond
  /// these four is rejected outright with `Unrecognized key: "<name>"`, and the
  /// whole signup fails. Username goes through [setUsername] afterwards; matric
  /// number has no endpoint on the server at all, so it is not sent.
  Future<User> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final data = await _client.post('/api/auth/register', body: {
      'fullName': fullName,
      'email': email,
      'password': password,
      'confirmPassword': password,
    });
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<User> login({required String email, required String password}) async {
    final data = await _client.post('/api/auth/login', body: {
      'email': email,
      'password': password,
    });
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  /// Signs in (creating the account the first time) with an ID token from
  /// Google's sheet on the phone.
  Future<User> googleSignIn(String idToken) async {
    final data = await _client.post('/api/auth/google/mobile', body: {
      'idToken': idToken,
    });
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await _client.post('/api/auth/logout');
    } finally {
      await _client.clearCookies();
    }
  }

  Future<MeResponse> me() async {
    final data = await _client.get('/api/auth/me');
    return MeResponse(
      user: User.fromJson(data['user'] as Map<String, dynamic>),
      needsUsername: (data['meta']?['needsUsername'] as bool?) ?? false,
    );
  }

  Future<User> setUsername(String username) async {
    final data =
        await _client.patch('/api/auth/username', body: {'username': username});
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<void> forgotPassword(String email) =>
      _client.post('/api/auth/forgot-password', body: {'email': email});

  Future<void> resendVerification(String email) =>
      _client.post('/api/auth/resend-verification', body: {'email': email});

  Future<User> updateProfile({
    String? fullName,
    bool? showOnLeaderboard,
  }) async {
    final data = await _client.patch('/api/auth/profile', body: {
      if (fullName != null) 'fullName': fullName,
      if (showOnLeaderboard != null) 'showOnLeaderboard': showOnLeaderboard,
    });
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _client.post('/api/auth/change-password', body: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
    // Server bumps tokenVersion, so existing cookies are now invalid.
    await _client.clearCookies();
  }

  /// Upload a new profile photo. The server crops it square and stores it;
  /// it takes JPEG, PNG or WebP up to 5 MB.
  Future<User> uploadAvatar(String path) async {
    final lower = path.toLowerCase();
    final type = lower.endsWith('.png')
        ? 'png'
        : lower.endsWith('.webp')
            ? 'webp'
            : 'jpeg';
    final form = FormData.fromMap({
      'avatar': await MultipartFile.fromFile(
        path,
        filename: 'avatar.$type',
        contentType: DioMediaType('image', type),
      ),
    });
    final data = await _client.post('/api/auth/profile/avatar', body: form);
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<User> deleteAvatar() async {
    final data = await _client.delete('/api/auth/profile/avatar');
    return User.fromJson(data['user'] as Map<String, dynamic>);
  }

  /// Close the account. Confirmed with the password, or for Google accounts
  /// with a fresh Google sign-in, because a session alone should not allow
  /// something this final from an unlocked phone.
  Future<void> deleteAccount({String? password, String? googleIdToken}) =>
      _client.post('/api/auth/delete-account', body: {
        if (password != null) 'password': password,
        if (googleIdToken != null) 'googleIdToken': googleIdToken,
      });
}
