import 'package:coffee_store/core/network/app_failure.dart';
import 'package:coffee_store/core/network/dio_error_mapper.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final options = RequestOptions(path: '/test');

  group('DioErrorMapper', () {
    test('maps cancellation and timeouts to CancelledFailure / NetworkFailure', () {
      expect(
        DioErrorMapper.map(
          DioException(requestOptions: options, type: DioExceptionType.cancel),
        ),
        isA<CancelledFailure>(),
      );

      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.connectionError,
      ]) {
        expect(
          DioErrorMapper.map(DioException(requestOptions: options, type: type)),
          isA<NetworkFailure>(),
        );
      }
    });

    test('maps restriction codes COUNTRY_NOT_AVAILABLE and APP_NOT_AVAILABLE', () {
      final countryErr = DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: 403,
          data: {'code': 'COUNTRY_NOT_AVAILABLE', 'message': 'Blocked region'},
        ),
      );
      expect(
        DioErrorMapper.map(countryErr),
        isA<CountryRestrictedFailure>().having(
          (f) => f.message,
          'message',
          'Blocked region',
        ),
      );

      final appErr = DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: 503,
          data: {'code': 'APP_NOT_AVAILABLE', 'message': 'Maintenance'},
        ),
      );
      expect(
        DioErrorMapper.map(appErr),
        isA<AppUnavailableFailure>().having(
          (f) => f.message,
          'message',
          'Maintenance',
        ),
      );
    });

    test('maps HTTP status codes 401, 403, 404, 422, 500', () {
      AppFailure mapStatus(int code, {dynamic data}) {
        return DioErrorMapper.map(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response<dynamic>(
              requestOptions: options,
              statusCode: code,
              data: data,
            ),
          ),
        );
      }

      expect(mapStatus(401), isA<UnauthorizedFailure>());
      expect(mapStatus(403), isA<ForbiddenFailure>());
      expect(mapStatus(404), isA<NotFoundFailure>());
      expect(mapStatus(500), isA<ServerFailure>());

      final validation = mapStatus(
        422,
        data: {
          'message': 'Invalid phone',
          'errors': {
            'phone': ['Required'],
          },
        },
      );
      expect(
        validation,
        isA<ValidationFailure>().having(
          (f) => f.fieldErrors['phone'],
          'fieldErrors',
          ['Required'],
        ),
      );
    });
  });
}
