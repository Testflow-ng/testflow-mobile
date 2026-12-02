import 'dart:io' show HttpHeaders;

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'api_config.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient._(this._dio, this._cookieJar);

  final Dio _dio;
  final PersistCookieJar _cookieJar;

  Future<Response<dynamic>>? _refreshCall;

  static Future<ApiClient> create() async {
    final dir = await getApplicationSupportDirectory();
    final cookieJar = PersistCookieJar(
      storage: FileStorage('${dir.path}/cookies'),
    );

    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        // Generous timeouts: the backend sleeps on the free tier and a cold
        // start can take well over 30 seconds.
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    dio.interceptors.add(CookieManager(cookieJar));

    final client = ApiClient._(dio, cookieJar);
    dio.interceptors.add(
      InterceptorsWrapper(onError: client._onError),
    );
    return client;
  }

  static const _authFlowPaths = [
    '/api/auth/refresh',
    '/api/auth/login',
    '/api/auth/register',
  ];

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final status = error.response?.statusCode;
    final path = error.requestOptions.path;
    final alreadyRetried = error.requestOptions.extra['retried'] == true;

    if (status == 401 &&
        !alreadyRetried &&
        !_authFlowPaths.any(path.contains)) {
      try {
        _refreshCall ??= _dio
            .post('/api/auth/refresh')
            .whenComplete(() => _refreshCall = null);
        await _refreshCall;

        // Drop the stale Cookie header before replaying the request.
        //
        // This is the whole reason sessions did not survive a restart. Dio's
        // cookie manager *prepends* whatever is already on the options to the
        // cookies it loads from the jar, so a retry built from the original
        // RequestOptions goes out as:
        //
        //     cookie: tf_access=<expired>; tf_access=<fresh>
        //
        // Express's cookie parser takes the first occurrence, so the server
        // read the expired token and answered 401 again — every time, once the
        // 15-minute access token had lapsed. Refreshing worked; replaying the
        // original request was what failed, and the 401 that came back looked
        // to the app like a dead session, so it signed the student out.
        //
        // Removing the header lets the manager repopulate it from the jar
        // alone, which now holds only the freshly rotated pair.
        final options = error.requestOptions
          ..extra['retried'] = true
          ..headers.remove(HttpHeaders.cookieHeader);
        final response = await _dio.fetch(options);
        return handler.resolve(response);
      } catch (_) {
        // Refresh failed; fall through with the original 401.
      }
    }

    handler.next(error);
  }

  /// [receiveTimeout] widens the default for the one request that can be
  /// genuinely large: a subject's whole question bank, downloaded over exactly
  /// the connection that made offline mode necessary.
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    Duration? receiveTimeout,
  }) =>
      _request(
        () => _dio.get(
          path,
          queryParameters: query,
          options: receiveTimeout == null
              ? null
              : Options(receiveTimeout: receiveTimeout),
        ),
      );

  Future<dynamic> post(String path, {Object? body}) =>
      _request(() => _dio.post(path, data: body));

  Future<dynamic> patch(String path, {Object? body}) =>
      _request(() => _dio.patch(path, data: body));

  Future<dynamic> delete(String path) => _request(() => _dio.delete(path));

  Future<dynamic> _request(Future<Response<dynamic>> Function() send) async {
    try {
      final response = await send();
      return response.data;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> clearCookies() => _cookieJar.deleteAll();

  /// Whether any auth cookie is stored for the API host.
  Future<bool> hasSession() async {
    final cookies = await Future.wait([
      _cookieJar.loadForRequest(Uri.parse('${ApiConfig.baseUrl}/api')),
      _cookieJar
          .loadForRequest(Uri.parse('${ApiConfig.baseUrl}/api/auth/refresh')),
    ]);
    return cookies
        .expand((list) => list)
        .any((c) => c.name == 'tf_access' || c.name == 'tf_refresh');
  }

  /// Fire-and-forget ping that wakes a sleeping backend early.
  void warmUp() {
    _dio
        .get(
          '/health',
          options: Options(
            receiveTimeout: const Duration(seconds: 90),
          ),
        )
        .ignore();
  }
}
