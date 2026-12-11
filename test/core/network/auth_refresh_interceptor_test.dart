import 'dart:convert';
import 'dart:typed_data';

import 'package:coffee_store/core/network/interceptors/auth_refresh_interceptor.dart';
import 'package:coffee_store/core/network/token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      _handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonBody(Map<String, dynamic> body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  group('AuthRefreshInterceptor', () {
    test('injects Bearer token unless skipAuth is true', () async {
      final storage = InMemoryTokenStorage(
        accessToken: 'initial_access',
        refreshToken: 'initial_refresh',
      );
      final recordedHeaders = <String?>[];

      final mainDio = Dio(BaseOptions(baseUrl: 'https://test.local'));
      final refreshDio = Dio(BaseOptions(baseUrl: 'https://test.local'));

      mainDio.httpClientAdapter = _FakeAdapter((options) async {
        recordedHeaders.add(options.headers['Authorization'] as String?);
        return _jsonBody({'ok': true}, 200);
      });

      mainDio.interceptors.add(
        AuthRefreshInterceptor(
          mainDio: mainDio,
          refreshDio: refreshDio,
          tokenStorage: storage,
          onSessionExpired: () async {},
        ),
      );

      await mainDio.get<dynamic>('/me');
      await mainDio.get<dynamic>(
        '/public',
        options: Options(extra: const {'skipAuth': true}),
      );

      expect(recordedHeaders, ['Bearer initial_access', null]);
    });

    test('deduplicates concurrent 401 refreshes and retries requests', () async {
      final storage = InMemoryTokenStorage(
        accessToken: 'expired_access',
        refreshToken: 'valid_refresh',
      );
      var refreshCalls = 0;
      var sessionExpiredCalls = 0;

      final mainDio = Dio(BaseOptions(baseUrl: 'https://test.local'));
      final refreshDio = Dio(BaseOptions(baseUrl: 'https://test.local'));

      refreshDio.httpClientAdapter = _FakeAdapter((options) async {
        refreshCalls++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return _jsonBody(
          {
            'access_token': 'fresh_access',
            'refresh_token': 'fresh_refresh',
          },
          200,
        );
      });

      mainDio.httpClientAdapter = _FakeAdapter((options) async {
        if (options.headers['Authorization'] == 'Bearer fresh_access') {
          return _jsonBody({'path': options.path}, 200);
        }
        return _jsonBody({'message': 'Unauthorized'}, 401);
      });

      mainDio.interceptors.add(
        AuthRefreshInterceptor(
          mainDio: mainDio,
          refreshDio: refreshDio,
          tokenStorage: storage,
          onSessionExpired: () async {
            sessionExpiredCalls++;
          },
        ),
      );

      final responses = await Future.wait([
        mainDio.get<dynamic>('/orders'),
        mainDio.get<dynamic>('/profile'),
      ]);

      expect(refreshCalls, 1);
      expect(sessionExpiredCalls, 0);
      expect(responses[0].data, {'path': '/orders'});
      expect(responses[1].data, {'path': '/profile'});
      expect(await storage.getAccessToken(), 'fresh_access');
      expect(await storage.getRefreshToken(), 'fresh_refresh');
    });

    test('clears tokens and triggers onSessionExpired when refresh fails',
        () async {
      final storage = InMemoryTokenStorage(
        accessToken: 'expired_access',
        refreshToken: 'revoked_refresh',
      );
      var sessionExpiredCalls = 0;

      final mainDio = Dio(BaseOptions(baseUrl: 'https://test.local'));
      final refreshDio = Dio(BaseOptions(baseUrl: 'https://test.local'));

      refreshDio.httpClientAdapter = _FakeAdapter((options) async {
        return _jsonBody({'message': 'Invalid refresh token'}, 401);
      });

      mainDio.httpClientAdapter = _FakeAdapter((options) async {
        return _jsonBody({'message': 'Unauthorized'}, 401);
      });

      mainDio.interceptors.add(
        AuthRefreshInterceptor(
          mainDio: mainDio,
          refreshDio: refreshDio,
          tokenStorage: storage,
          onSessionExpired: () async {
            sessionExpiredCalls++;
          },
        ),
      );

      await expectLater(
        () => mainDio.get<dynamic>('/profile'),
        throwsA(isA<DioException>()),
      );

      expect(sessionExpiredCalls, 1);
      expect(await storage.getAccessToken(), isNull);
      expect(await storage.getRefreshToken(), isNull);
    });
  });
}
