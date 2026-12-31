import 'package:dio/dio.dart';

/// Adds the `X-API-Key` header to every outgoing request.
///
/// The Laravel middleware `EnsureValidApiKey` rejects requests without a
/// valid key with 401, so attaching it centrally here - instead of per call -
/// means a new endpoint can never forget the header.
///
/// Installed by `createApiClient` in `core/network/api_client.dart`.
class ApiKeyInterceptor extends Interceptor {
  /// Creates the interceptor with the key supplied via `--dart-define`.
  const ApiKeyInterceptor({required this.apiKey});

  /// Secret value sent in the X-API-Key header.
  final String apiKey;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['X-API-Key'] = apiKey;

    handler.next(options);
  }
}
