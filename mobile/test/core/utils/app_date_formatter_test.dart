import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/core/utils/app_date_formatter.dart';

void main() {
  group('AppDateFormatter.formatDate', () {
    test('formats a regular date as day month year', () {
      expect(AppDateFormatter.formatDate(DateTime(2020, 1, 15)), '15 Jan 2020');
    });

    test('formats a leap day correctly', () {
      expect(AppDateFormatter.formatDate(DateTime(2020, 2, 29)), '29 Feb 2020');
    });

    test('keeps single-digit days without padding for readability', () {
      expect(AppDateFormatter.formatDate(DateTime(2025, 12, 3)), '3 Dec 2025');
    });

    test('formats the last day of the year', () {
      expect(AppDateFormatter.formatDate(DateTime(2026, 12, 31)), '31 Dec 2026');
    });
  });
}
