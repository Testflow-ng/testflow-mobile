import 'dart:io' show HttpHeaders;
import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter_test/flutter_test.dart';

/// The 401-refresh-retry path, with a fake server.
///
/// The bug this pins down: dio's cookie manager prepends the header already on
/// the RequestOptions to the cookies it loads from the jar, so replaying the
/// original request after a refresh sent the expired token *and* the fresh one
/// — expired first. Every session died 15 minutes after sign-in.
void main() {
  late CookieJar jar;
  late Dio dio;
  late List<String?> sentCookieHeaders;

  /// Mirrors ApiClient's interceptor.
  void installRefreshInterceptor(Dio dio, {required bool stripStaleHeader}) {
    Future<Response<dynamic>>? refreshCall;
    dio.interceptors.add(InterceptorsWrapper(
      onError: (error, handler) async {
        final retried = error.requestOptions.extra['retried'] == true;
        if (error.response?.statusCode == 401 &&
            !retried &&
            !error.requestOptions.path.contains('/refresh')) {
          refreshCall ??= dio
              .post('/api/auth/refresh')
              .whenComplete(() => refreshCall = null);
          await refreshCall;
          final options = error.requestOptions..extra['retried'] = true;
          if (stripStaleHeader) {
            options.headers.remove(HttpHeaders.cookieHeader);
          }
          return handler.resolve(await dio.fetch(options));
        }
        handler.next(error);
      },
    ));
  }

  setUp(() async {
    jar = CookieJar();
    sentCookieHeaders = [];
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'));
    dio.interceptors.add(CookieManager(jar));

    // The expired access token the app starts the launch with.
    await jar.saveFromResponse(Uri.parse('https://api.test/'), [
      Cookie('tf_access', 'EXPIRED')..path = '/',
    ]);

    dio.httpClientAdapter = _FakeAdapter(
      onRequest: (options) {
        final header = options.headers[HttpHeaders.cookieHeader] as String?;
        sentCookieHeaders.add(header);

        if (options.path.contains('/refresh')) {
          return ResponseBody.fromString('{"ok":true}', 200, headers: {
            HttpHeaders.setCookieHeader: ['tf_access=FRESH; Path=/'],
            Headers.contentTypeHeader: [Headers.jsonContentType],
          });
        }
        // The server reads the first tf_access it is given, as Express does.
        final first = RegExp(r'tf_access=([^;]+)').firstMatch(header ?? '');
        final ok = first?.group(1) == 'FRESH';
        return ResponseBody.fromString(
          ok ? '{"user":"me"}' : '{"error":"unauthorised"}',
          ok ? 200 : 401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType]
          },
        );
      },
    );
  });

  test('without the fix, the retry replays the expired cookie and 401s',
      () async {
    installRefreshInterceptor(dio, stripStaleHeader: false);

    await expectLater(
      dio.get('/api/auth/me'),
      throwsA(isA<DioException>().having(
        (e) => e.response?.statusCode,
        'status',
        401,
      )),
    );

    final retryHeader = sentCookieHeaders.last!;
    expect(
      'tf_access='.allMatches(retryHeader).length,
      2,
      reason: 'the expired and fresh tokens were both sent: $retryHeader',
    );
    expect(
        retryHeader.indexOf('EXPIRED'), lessThan(retryHeader.indexOf('FRESH')),
        reason: 'and the expired one came first, which is the one read');
  });

  test('with the fix, the retry sends only the fresh cookie and succeeds',
      () async {
    installRefreshInterceptor(dio, stripStaleHeader: true);

    final response = await dio.get('/api/auth/me');
    expect(response.statusCode, 200);

    final retryHeader = sentCookieHeaders.last!;
    expect(retryHeader, contains('FRESH'));
    expect(retryHeader, isNot(contains('EXPIRED')));
  });
}

class _FakeAdapter implements HttpClientAdapter {
  final ResponseBody Function(RequestOptions options) onRequest;

  _FakeAdapter({required this.onRequest});

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? _,
          Future<void>? __) async =>
      onRequest(options);

  @override
  void close({bool force = false}) {}
}
