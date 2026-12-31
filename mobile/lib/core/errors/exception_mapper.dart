import 'package:dio/dio.dart';

import 'app_exception.dart';

/// Translates low-level [DioException]s into the app's typed exceptions.
///
/// The bloc layer only ever deals with [AppException]s, so the error view can
/// show a friendly, actionable message without knowing anything about Dio.
/// Unit tested in `test/core/errors/exception_mapper_test.dart`.
///
/// Called by `EmployeeApiService` when a request fails at the transport or
/// HTTP-status level.
AppException mapDioExceptionToAppException(DioException exception) {
  switch (exception.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
      return const NetworkException();
    case DioExceptionType.badCertificate:
      return const NetworkException('Secure connection failed. Please try again.');
    case DioExceptionType.cancel:
      return const NetworkException('The request was cancelled.');
    case DioExceptionType.unknown:
      return NetworkException(exception.message ?? 'Something went wrong with the network.');
    case DioExceptionType.badResponse:
      return _mapBadResponse(exception.response);
  }
}

/// Maps a completed HTTP response with an error status code.
///
/// 401/403 mean the API key was rejected; 429 is the rate limiter; other
/// statuses surface the server's own message when the body is the documented
/// error envelope, otherwise a generic message.
AppException _mapBadResponse(Response<dynamic>? response) {
  final statusCode = response?.statusCode;

  return switch (statusCode) {
    401 || 403 => const UnauthorizedException(),
    429 => const RateLimitException(),
    _ => ServerException(_serverMessage(response)),
  };
}

/// Extracts the `message` field from a Laravel error envelope, if present.
String _serverMessage(Response<dynamic>? response) {
  final body = response?.data;

  if (body is Map<String, dynamic> && body['message'] is String) {
    return body['message'] as String;
  }

  return const ServerException().message;
}
