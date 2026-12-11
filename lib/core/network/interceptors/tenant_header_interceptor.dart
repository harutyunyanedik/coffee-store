import 'package:dio/dio.dart';

/// Injects multi-tenant partner and locale headers on every request.
class TenantHeaderInterceptor extends Interceptor {
  TenantHeaderInterceptor({
    required String partnerId,
    required String Function() localeProvider,
  })  : _partnerId = partnerId,
        _localeProvider = localeProvider;

  final String _partnerId;
  final String Function() _localeProvider;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['X-Partner-Id'] = _partnerId;
    options.headers['Accept'] = 'application/json';
    options.headers['Accept-Language'] = _localeProvider();
    handler.next(options);
  }
}
