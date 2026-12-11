import 'dart:async';

import 'package:dio/dio.dart';

import '../token_storage.dart';

/// Queued interceptor that attaches access tokens and deduplicates 401 refreshes.
class AuthRefreshInterceptor extends QueuedInterceptor {
  AuthRefreshInterceptor({
    required Dio mainDio,
    required Dio refreshDio,
    required TokenStorage tokenStorage,
    required Future<void> Function() onSessionExpired,
    this.refreshPath = '/auth/refresh',
  })  : _mainDio = mainDio,
        _refreshDio = refreshDio,
        _tokenStorage = tokenStorage,
        _onSessionExpired = onSessionExpired;

  final Dio _mainDio;
  final Dio _refreshDio;
  final TokenStorage _tokenStorage;
  final Future<void> Function() _onSessionExpired;
  final String refreshPath;

  Completer<String?>? _refreshCompleter;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['skipAuth'] == true) {
      handler.next(options);
      return;
    }

    final accessToken = await _tokenStorage.getAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final options = err.requestOptions;

    final shouldRefresh = statusCode == 401 &&
        options.extra['skipAuth'] != true &&
        options.extra['_retried'] != true &&
        !options.path.contains(refreshPath);

    if (!shouldRefresh) {
      handler.next(err);
      return;
    }

    if (_refreshCompleter != null) {
      final newToken = await _refreshCompleter!.future;
      if (newToken == null) {
        handler.next(err);
        return;
      }
      await _retryRequest(options, newToken, err, handler);
      return;
    }

    // Because QueuedInterceptor serializes onError, a preceding queued request
    // may have already refreshed the token before this request entered onError.
    final latestToken = await _tokenStorage.getAccessToken();
    final failedAuthHeader = options.headers['Authorization'] as String?;
    if (latestToken != null &&
        latestToken.isNotEmpty &&
        failedAuthHeader != 'Bearer $latestToken') {
      await _retryRequest(options, latestToken, err, handler);
      return;
    }

    final completer = Completer<String?>();
    _refreshCompleter = completer;

    String? newAccessToken;
    try {
      newAccessToken = await _executeRefresh();
      completer.complete(newAccessToken);
    } catch (_) {
      if (!completer.isCompleted) {
        completer.complete(null);
      }
      newAccessToken = null;
    } finally {
      _refreshCompleter = null;
    }

    if (newAccessToken == null) {
      await _tokenStorage.clear();
      await _onSessionExpired();
      handler.next(err);
      return;
    }

    await _retryRequest(options, newAccessToken, err, handler);
  }

  Future<String?> _executeRefresh() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      return null;
    }

    final response = await _refreshDio.post<dynamic>(
      refreshPath,
      data: {'refresh_token': refreshToken},
      options: Options(extra: const {'skipAuth': true}),
    );

    final raw = response.data;
    if (raw is! Map) return null;

    final payload = raw['data'] is Map ? raw['data'] as Map : raw;
    final access =
        (payload['access_token'] ?? payload['accessToken']) as String?;
    final refresh =
        (payload['refresh_token'] ?? payload['refreshToken']) as String?;

    if (access == null || access.isEmpty) {
      return null;
    }

    await _tokenStorage.saveTokens(
      accessToken: access,
      refreshToken: (refresh != null && refresh.isNotEmpty)
          ? refresh
          : refreshToken,
    );

    return access;
  }

  Future<void> _retryRequest(
    RequestOptions options,
    String newAccessToken,
    DioException originalError,
    ErrorInterceptorHandler handler,
  ) async {
    try {
      options.headers['Authorization'] = 'Bearer $newAccessToken';
      options.extra['_retried'] = true;
      final response = await _mainDio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    } catch (_) {
      handler.next(originalError);
    }
  }
}
