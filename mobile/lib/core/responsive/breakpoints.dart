/// Responsive breakpoints and derived layout values (SPEC.md §8).
///
/// One place decides how window width maps to window size, grid columns and
/// maximum content width, so the screen and the layout tests agree by
/// construction. Unit tested in `test/core/responsive/breakpoints_test.dart`.
library;

/// Coarse window size classes shared by layout decisions.
enum WindowSize {
  /// Phones: under 600 logical pixels wide.
  compact,

  /// Tablets: 600 to 1024 logical pixels wide.
  medium,

  /// Desktop-class windows: above 1024 logical pixels wide.
  expanded,
}

/// Breakpoint thresholds and helpers.
class Breakpoints {
  /// Width at which the two-column tablet layout starts.
  static const double mediumMin = 600;

  /// Width at which the expanded (3-4 column, centred) layout starts.
  static const double expandedMin = 1024;

  /// Width at which a fourth column is useful.
  static const double wideMin = 1440;

  /// Maximum content width on expanded layouts; keeps lines readable on
  /// very wide windows.
  static const double maxContentWidth = 1200;

  /// Prevent instantiation; every member is static.
  Breakpoints._();

  /// Maps a logical window width to its [WindowSize] class.
  static WindowSize sizeFor(double width) {
    if (width < mediumMin) return WindowSize.compact;
    if (width < expandedMin) return WindowSize.medium;

    return WindowSize.expanded;
  }

  /// Grid columns for a given logical width: 1 / 2 / 3, then 4 on very
  /// wide windows (SPEC.md §8).
  static int gridColumnsFor(double width) {
    if (width < mediumMin) return 1;
    if (width < expandedMin) return 2;
    if (width < wideMin) return 3;

    return 4;
  }

  /// Whether details should open as a dialog (medium and wider) instead of
  /// a bottom sheet (compact).
  static bool shouldUseDialog(double width) => width >= mediumMin;

  /// Whether content should be centred and capped at [maxContentWidth].
  static bool shouldCapContentWidth(double width) => width >= expandedMin;
}
