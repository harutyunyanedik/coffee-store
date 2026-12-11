import 'package:equatable/equatable.dart';

/// Base typed failure returned by repositories and the API client.
sealed class AppFailure extends Equatable {
  const AppFailure({
    required this.message,
    this.statusCode,
    this.code,
  });

  final String message;
  final int? statusCode;
  final String? code;

  @override
  List<Object?> get props => [message, statusCode, code];
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure({
    super.message = 'Network connection error. Please try again.',
    super.statusCode,
    super.code,
  });
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure({
    super.message = 'Your session has expired. Please sign in again.',
    super.statusCode = 401,
    super.code,
  });
}

final class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure({
    super.message = 'You do not have permission to perform this action.',
    super.statusCode = 403,
    super.code,
  });
}

final class CountryRestrictedFailure extends AppFailure {
  const CountryRestrictedFailure({
    super.message = 'This service is not available in your country.',
    super.statusCode = 403,
    super.code = 'COUNTRY_NOT_AVAILABLE',
  });
}

final class AppUnavailableFailure extends AppFailure {
  const AppUnavailableFailure({
    super.message = 'The application is currently unavailable.',
    super.statusCode = 503,
    super.code = 'APP_NOT_AVAILABLE',
  });
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure({
    super.message = 'Please check the entered information.',
    super.statusCode = 422,
    super.code,
    this.fieldErrors = const {},
  });

  final Map<String, List<String>> fieldErrors;

  @override
  List<Object?> get props => [message, statusCode, code, fieldErrors];
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure({
    super.message = 'Requested resource was not found.',
    super.statusCode = 404,
    super.code,
  });
}

final class ServerFailure extends AppFailure {
  const ServerFailure({
    super.message = 'Server error. Please try again later.',
    super.statusCode = 500,
    super.code,
  });
}

final class CancelledFailure extends AppFailure {
  const CancelledFailure({
    super.message = 'Request was cancelled.',
    super.statusCode,
    super.code,
  });
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure({
    super.message = 'An unexpected error occurred.',
    super.statusCode,
    super.code,
  });
}
