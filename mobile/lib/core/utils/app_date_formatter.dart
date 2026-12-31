/// Formats dates for display without pulling in the `intl` package.
///
/// The backend sends ISO `yyyy-mm-dd` strings; this helper renders a compact,
/// readable British-English format used on cards and detail sheets.
/// Unit tested in `test/core/utils/app_date_formatter_test.dart`.
library;

/// Formats [DateTime] values as human-friendly display strings.
class AppDateFormatter {
  /// Month abbreviations, January first.
  static const List<String> _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// Prevent instantiation; every member is static.
  AppDateFormatter._();

  /// Formats a date as `15 Jan 2020`.
  ///
  /// Input: any [DateTime] (time-of-day is ignored). Output: the display
  /// string, safe for narrow layouts.
  static String formatDate(DateTime date) {
    return '${date.day} ${_monthNames[date.month - 1]} ${date.year}';
  }
}
