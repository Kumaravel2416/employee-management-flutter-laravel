/// Compile-time environment values supplied with `--dart-define`.
///
/// Keeping every environment knob here means no other file reads
/// String.fromEnvironment, and tests or builds can be reconfigured with a
/// single flag (see README.md § Running the mobile app).
///
/// Consumed by [ApiClient.create] (via `injection.dart`) to build the Dio
/// client that talks to the Laravel backend.
library;

/// Base URL of the Laravel API, without a trailing slash.
///
/// - Android emulator: http://10.0.2.2:8000 (host loopback alias).
/// - iOS simulator:    http://127.0.0.1:8000
/// - Real device:      LAN IP or, in production, an HTTPS domain.
///
/// Plain HTTP is only permitted in debug builds; [ApiClient] enforces this.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000',
);

/// Value sent in the X-API-Key header, checked by Laravel middleware.
///
/// Supplied at build time with `--dart-define=API_KEY=...` so it is not a
/// Dart literal that can be grepped from source. SECURITY.md/README.md
/// document honestly that any key shipped in a binary can still be extracted,
/// which is why production needs real user authentication instead.
const String apiKey = String.fromEnvironment(
  'API_KEY',
  defaultValue: 'employee-management-demo-key',
);
