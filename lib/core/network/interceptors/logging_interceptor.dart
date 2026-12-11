import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Debug-only network logger that redacts sensitive credentials.
class RedactingLoggingInterceptor extends Interceptor {
  static const _sensitiveHeaders = {'authorization', 'cookie', 'set-cookie'};

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      final safeHeaders = _redactHeaders(options.headers);
      debugPrint(
        '[HTTP ->] ${options.method} ${options.uri} headers=$safeHeaders',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      debugPrint(
        '[HTTP <-] ${response.statusCode} ${response.requestOptions.uri}',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '[HTTP !!] ${err.response?.statusCode ?? err.type.name} '
        '${err.requestOptions.uri}: ${err.message}',
      );
    }
    handler.next(err);
  }

  Map<String, dynamic> _redactHeaders(Map<String, dynamic> headers) {
    return headers.map((key, value) {
      if (_sensitiveHeaders.contains(key.toLowerCase())) {
        return MapEntry(key, '***REDACTED***');
      }
      return MapEntry(key, value);
    });
  }
}
