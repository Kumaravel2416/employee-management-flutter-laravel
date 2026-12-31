/// Typed application exceptions with user-friendly messages.
///
/// Every layer above the API service catches or propagates these instead of
/// raw Dio errors, so the UI can always display `message` directly.
/// Produced by `mapDioExceptionToAppException` and by the envelope parsing in
/// `EmployeeApiService`.
library;

/// Base type for every failure this app can surface.
sealed class AppException implements Exception {
  /// Creates an exception carrying a ready-to-display message.
  const AppException(this.message);

  /// Human-readable explanation shown on the error view.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The device is offline, the server is unreachable, or the request timed out.
final class NetworkException extends AppException {
  /// Creates a network failure with an optional custom message.
  const NetworkException([
    super.message = 'No internet connection. Check your network and try again.',
  ]);
}

/// The server rejected the configured API key (401/403).
final class UnauthorizedException extends AppException {
  /// Creates an authentication failure with an optional custom message.
  const UnauthorizedException([
    super.message = 'Unauthorized. The app was rejected by the server; check its API key.',
  ]);
}

/// The API's rate limiter kicked in (429). Retrying after a pause fixes it.
final class RateLimitException extends AppException {
  /// Creates a rate-limit failure with an optional custom message.
  const RateLimitException([
    super.message = 'Too many requests. Please wait a moment and try again.',
  ]);
}

/// The server answered with an unexpected error or error status.
final class ServerException extends AppException {
  /// Creates a server failure with an optional custom message.
  const ServerException([
    super.message = 'The server is having trouble right now. Please try again later.',
  ]);
}

/// The response body did not match the documented API contract.
final class ParseException extends AppException {
  /// Creates a parsing failure with an optional custom message.
  const ParseException([
    super.message = 'The server sent an unexpected response.',
  ]);
}
