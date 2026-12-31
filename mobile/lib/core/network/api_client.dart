import 'package:dio/dio.dart';

import 'api_timeouts.dart';
import 'interceptors/api_key_interceptor.dart';

/// Builds the shared Dio client for the Employee API.
///
/// Centralising client setup guarantees every request shares the same base
/// URL, timeouts, JSON accept header and API-key interceptor. Created once in
/// `injection.dart` and injected into `EmployeeApiService`.
///
/// Input: the API base URL (from `--dart-define`) and the API key to send in
/// the X-API-Key header. Output: a configured [Dio] instance.
///
/// Throws [StateError] when the base URL uses plain HTTP in a release build -
/// cleartext traffic is deliberately limited to debug builds (README.md
/// § Security; the Android debug manifest mirrors this at the OS level).
Dio createApiClient({required String baseUrl, required String apiKey}) {
  final baseUri = Uri.parse(baseUrl);
  ensureSchemeIsAllowed(baseUri: baseUri, isDebugBuild: !bool.fromEnvironment('dart.vm.product'));

  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: connectionTimeout,
      receiveTimeout: receiveTimeout,
      headers: {Headers.acceptHeader: Headers.jsonContentType},
    ),
  );

  dio.interceptors.add(ApiKeyInterceptor(apiKey: apiKey));

  return dio;
}

/// Refuses plain-HTTP base URLs outside debug builds.
///
/// Android 9+ and iOS ATS block cleartext anyway; failing fast here gives a
/// clear developer error instead of a confusing OS-level network failure.
///
/// Input: the parsed base URL and whether the current build allows plain
/// HTTP (debug/profile builds only). Output: none; throws [StateError] when
/// the combination is unsafe.
void ensureSchemeIsAllowed({required Uri baseUri, required bool isDebugBuild}) {
  final usesPlainHttp = baseUri.scheme == 'http';
  if (usesPlainHttp && !isDebugBuild) {
    throw StateError(
      'Refusing to use plain HTTP "$baseUri" in a release build. '
      'Build with an https:// API_BASE_URL or use a debug build.',
    );
  }
}
