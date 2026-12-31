import 'dart:async';

import 'package:google_fonts/google_fonts.dart';

/// Global test configuration, executed once before any test.
///
/// Disabling google_fonts runtime fetching keeps widget tests hermetic: the
/// Inter font files bundled as assets are used, and no test can ever reach
/// the network (SPEC.md §13, quality gates).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFonts.config.allowRuntimeFetching = false;

  await testMain();
}
