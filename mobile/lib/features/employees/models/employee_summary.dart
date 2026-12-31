import 'package:equatable/equatable.dart';

import 'employee_model.dart';

/// Aggregate counts for the summary cards (SPEC.md FR-3).
///
/// Computed client-side from the loaded list - a single source of truth for
/// the UI - instead of duplicating the numbers in the API's `meta`.
/// Unit tested in `test/features/employees/models/employee_summary_test.dart`.
final class EmployeeSummary extends Equatable {
  /// Creates an immutable summary.
  const EmployeeSummary({
    required this.total,
    required this.activeCount,
    required this.inactiveCount,
    required this.highlightedCount,
  });

  /// Derives the counts from a loaded employee list.
  factory EmployeeSummary.fromEmployees(List<Employee> employees) {
    return EmployeeSummary(
      total: employees.length,
      activeCount: employees.where((employee) => employee.isActive).length,
      inactiveCount: employees.where((employee) => !employee.isActive).length,
      highlightedCount: employees.where((employee) => employee.isHighlighted).length,
    );
  }

  /// Number of employees returned by the API.
  final int total;

  /// How many of them are active.
  final int activeCount;

  /// How many of them are inactive.
  final int inactiveCount;

  /// How many are highlighted (active with more than 5 years).
  final int highlightedCount;

  @override
  List<Object?> get props => [total, activeCount, inactiveCount, highlightedCount];
}
