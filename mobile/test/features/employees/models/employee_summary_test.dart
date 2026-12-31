import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/features/employees/models/employee_summary.dart';

import '../../../helpers/sample_employees.dart';

void main() {
  group('EmployeeSummary.fromEmployees', () {
    test('counts totals, active, inactive and highlighted employees', () {
      final summary = EmployeeSummary.fromEmployees(sampleEmployees);

      expect(summary.total, 5);
      expect(summary.activeCount, 4);
      expect(summary.inactiveCount, 1);
      expect(summary.highlightedCount, 2);
    });

    test('produces an all-zero summary for an empty list', () {
      final summary = EmployeeSummary.fromEmployees(const []);

      expect(summary.total, 0);
      expect(summary.activeCount, 0);
      expect(summary.inactiveCount, 0);
      expect(summary.highlightedCount, 0);
    });

    test('highlighted employees are a subset of active employees', () {
      final summary = EmployeeSummary.fromEmployees(sampleEmployees);

      expect(summary.highlightedCount, lessThanOrEqualTo(summary.activeCount));
    });

    test('sums active and inactive to the total', () {
      final summary = EmployeeSummary.fromEmployees(sampleEmployees);

      expect(summary.activeCount + summary.inactiveCount, summary.total);
    });
  });
}
