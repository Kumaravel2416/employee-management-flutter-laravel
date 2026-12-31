import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/core/errors/app_exception.dart';
import 'package:employee_management/core/errors/exception_mapper.dart';

void main() {
  group('mapDioExceptionToAppException', () {
    test('maps connection errors to NetworkException', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/api/v1/employees'),
        type: DioExceptionType.connectionError,
      );

      expect(mapDioExceptionToAppException(exception), isA<NetworkException>());
    });

    test('maps receive timeouts to NetworkException', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/api/v1/employees'),
        type: DioExceptionType.receiveTimeout,
      );

      expect(mapDioExceptionToAppException(exception), isA<NetworkException>());
    });

    test('maps cancelled requests to NetworkException with its own message', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/api/v1/employees'),
        type: DioExceptionType.cancel,
      );

      final mapped = mapDioExceptionToAppException(exception);

      expect(mapped, isA<NetworkException>());
      expect(mapped.message, 'The request was cancelled.');
    });

    test('maps 401 responses to UnauthorizedException', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/api/v1/employees'),
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: RequestOptions(path: '/api/v1/employees'),
          statusCode: 401,
        ),
      );

      expect(mapDioExceptionToAppException(exception), isA<UnauthorizedException>());
    });

    test('maps 429 responses to RateLimitException', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/api/v1/employees'),
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: RequestOptions(path: '/api/v1/employees'),
          statusCode: 429,
        ),
      );

      expect(mapDioExceptionToAppException(exception), isA<RateLimitException>());
    });

    test('maps 500 responses to ServerException with the default message', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/api/v1/employees'),
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: RequestOptions(path: '/api/v1/employees'),
          statusCode: 500,
        ),
      );

      expect(
        mapDioExceptionToAppException(exception),
        isA<ServerException>().having(
          (error) => error.message,
          'message',
          const ServerException().message,
        ),
      );
    });

    test('surfaces the server envelope message for other error statuses', () {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/api/v1/employees'),
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: RequestOptions(path: '/api/v1/employees'),
          statusCode: 503,
          data: <String, dynamic>{'success': false, 'message': 'Upgrading.'},
        ),
      );

      expect(
        mapDioExceptionToAppException(exception),
        isA<ServerException>().having((error) => error.message, 'message', 'Upgrading.'),
      );
    });
  });
}
