import 'package:dio/dio.dart';

import '../../flavors/partner_config.dart';
import 'dio_error_mapper.dart';
import 'interceptors/auth_refresh_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'interceptors/tenant_header_interceptor.dart';
import 'result.dart';
import 'token_storage.dart';

/// Typed HTTP client wrapping [Dio] and returning exhaustive [Result] values.
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<Result<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    bool skipAuth = false,
    required T Function(dynamic data) parser,
  }) {
    return _request(
      path,
      method: 'GET',
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      skipAuth: skipAuth,
      parser: parser,
    );
  }

  Future<Result<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    bool skipAuth = false,
    String? idempotencyKey,
    required T Function(dynamic data) parser,
  }) {
    return _request(
      path,
      method: 'POST',
      data: data,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      skipAuth: skipAuth,
      idempotencyKey: idempotencyKey,
      parser: parser,
    );
  }

  Future<Result<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    bool skipAuth = false,
    String? idempotencyKey,
    required T Function(dynamic data) parser,
  }) {
    return _request(
      path,
      method: 'PUT',
      data: data,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      skipAuth: skipAuth,
      idempotencyKey: idempotencyKey,
      parser: parser,
    );
  }

  Future<Result<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    bool skipAuth = false,
    String? idempotencyKey,
    required T Function(dynamic data) parser,
  }) {
    return _request(
      path,
      method: 'PATCH',
      data: data,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      skipAuth: skipAuth,
      idempotencyKey: idempotencyKey,
      parser: parser,
    );
  }

  Future<Result<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    bool skipAuth = false,
    required T Function(dynamic data) parser,
  }) {
    return _request(
      path,
      method: 'DELETE',
      data: data,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      skipAuth: skipAuth,
      parser: parser,
    );
  }

  Future<Result<T>> _request<T>(
    String path, {
    required String method,
    Object? data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    bool skipAuth = false,
    String? idempotencyKey,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: Options(
          method: method,
          headers: idempotencyKey != null
              ? {'Idempotency-Key': idempotencyKey}
              : null,
          extra: {'skipAuth': skipAuth},
        ),
      );
      return Success<T>(parser(response.data));
    } catch (error) {
      return Failure<T>(DioErrorMapper.map(error));
    }
  }
}

/// Pair of configured [Dio] instances (main + isolated refresh client).
class DioBundle {
  const DioBundle({
    required this.mainDio,
    required this.refreshDio,
  });

  final Dio mainDio;
  final Dio refreshDio;
}

/// Factory creating flavor-scoped [Dio] instances with the full interceptor chain.
abstract final class DioFactory {
  static DioBundle create({
    required PartnerConfig config,
    required TokenStorage tokenStorage,
    required String Function() localeProvider,
    required Future<void> Function() onSessionExpired,
  }) {
    final baseOptions = BaseOptions(
      baseUrl: config.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 15),
      responseType: ResponseType.json,
    );

    final tenantInterceptor = TenantHeaderInterceptor(
      partnerId: config.partnerId,
      localeProvider: localeProvider,
    );
    final loggingInterceptor = RedactingLoggingInterceptor();

    final refreshDio = Dio(baseOptions)
      ..interceptors.addAll([
        tenantInterceptor,
        loggingInterceptor,
      ]);

    final mainDio = Dio(baseOptions);
    mainDio.interceptors.addAll([
      tenantInterceptor,
      AuthRefreshInterceptor(
        mainDio: mainDio,
        refreshDio: refreshDio,
        tokenStorage: tokenStorage,
        onSessionExpired: onSessionExpired,
      ),
      loggingInterceptor,
    ]);

    return DioBundle(mainDio: mainDio, refreshDio: refreshDio);
  }
}
