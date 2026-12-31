/// Timing and behaviour constants for the Dio HTTP client.
///
/// Kept in one place so callers do not scatter magic durations; generous
/// enough for a slow mobile network, short enough that the user sees the
/// error state instead of an endless spinner.
library;

/// Gives up connecting after this long (poor signal / server down).
const Duration connectionTimeout = Duration(seconds: 15);

/// Gives up waiting for the response body after this long.
const Duration receiveTimeout = Duration(seconds: 15);
