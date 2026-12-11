import 'package:dio/dio.dart';

import 'app_failure.dart';

/// Maps raw [DioException] and runtime errors to typed [AppFailure] subtypes.
abstract final class DioErrorMapper {
  static AppFailure map(Object error) {
    if (error is AppFailure) return error;
    if (error is! DioException) {
      return UnknownFailure(message: error.toString());
    }

    switch (error.type) {
      case DioExceptionType.cancel:
        return const CancelledFailure();
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badCertificate:
        return const NetworkFailure(
          message: 'Secure connection could not be verified.',
        );
      case DioExceptionType.badResponse:
        return _mapBadResponse(error.response);
      case DioExceptionType.unknown:
        if (error.error != null &&
            error.error.toString().contains('SocketException')) {
          return const NetworkFailure();
        }
        return UnknownFailure(
          message: error.message ?? 'An unexpected network error occurred.',
        );
    }
  }

  static AppFailure _mapBadResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final data = response?.data;

    String? code;
    String? message;
    var fieldErrors = const <String, List<String>>{};

    if (data is Map) {
      final rawCode = data['code'];
      if (rawCode is String && rawCode.isNotEmpty) {
        code = rawCode;
      }
      final rawMessage = data['message'] ?? data['error'];
      if (rawMessage is String && rawMessage.isNotEmpty) {
        message = rawMessage;
      }
      fieldErrors = _parseFieldErrors(data['errors']);
    }

    if (code == 'COUNTRY_NOT_AVAILABLE') {
      return CountryRestrictedFailure(
        message: message ?? 'This service is not available in your country.',
        statusCode: statusCode ?? 403,
        code: code,
      );
    }

    if (code == 'APP_NOT_AVAILABLE') {
      return AppUnavailableFailure(
        message: message ?? 'The application is currently unavailable.',
        statusCode: statusCode ?? 503,
        code: code,
      );
    }

    switch (statusCode) {
      case 400:
      case 422:
        return ValidationFailure(
          message: message ?? 'Please check the entered information.',
          statusCode: statusCode,
          code: code,
          fieldErrors: fieldErrors,
        );
      case 401:
        return UnauthorizedFailure(
          message: message ?? 'Your session has expired. Please sign in again.',
          statusCode: statusCode,
          code: code,
        );
      case 403:
        return ForbiddenFailure(
          message:
              message ?? 'You do not have permission to perform this action.',
          statusCode: statusCode,
          code: code,
        );
      case 404:
        return NotFoundFailure(
          message: message ?? 'Requested resource was not found.',
          statusCode: statusCode,
          code: code,
        );
      default:
        if (statusCode != null && statusCode >= 500) {
          return ServerFailure(
            message: message ?? 'Server error. Please try again later.',
            statusCode: statusCode,
            code: code,
          );
        }
        return UnknownFailure(
          message: message ?? 'An unexpected error occurred.',
          statusCode: statusCode,
          code: code,
        );
    }
  }

  static Map<String, List<String>> _parseFieldErrors(dynamic rawErrors) {
    if (rawErrors is! Map) return const {};
    final parsed = <String, List<String>>{};
    rawErrors.forEach((key, value) {
      final field = key.toString();
      if (value is List) {
        parsed[field] = value.map((e) => e.toString()).toList();
      } else if (value != null) {
        parsed[field] = [value.toString()];
      }
    });
    return parsed;
  }
}
