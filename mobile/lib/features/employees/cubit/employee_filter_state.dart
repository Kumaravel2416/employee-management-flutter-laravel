import 'package:equatable/equatable.dart';

import '../models/employee_filter.dart';
import '../models/employee_model.dart';
import '../models/employee_sort_option.dart';

/// Immutable filter/sort/query state for the employee list (SPEC.md FR-4-6).
///
/// [applyTo] is a pure function - the same list plus the same state always
/// produces the same visible list - which makes it unit-testable without any
/// cubit or widget.
final class EmployeeFilterState extends Equatable {
  /// Creates the state with defaults: no query, all employees, name A-Z.
  const EmployeeFilterState({
    this.searchQuery = '',
    this.filter = EmployeeFilter.all,
    this.sortOption = EmployeeSortOption.nameAscending,
  });

  /// Current search text (already trimmed by the cubit).
  final String searchQuery;

  /// Current status filter.
  final EmployeeFilter filter;

  /// Current sort order.
  final EmployeeSortOption sortOption;

  /// Whether the user has typed anything or chosen a non-default filter,
  /// used to pick between the "no results" and "no employees" empty states.
  bool get hasActiveFilters =>
      searchQuery.isNotEmpty || filter != EmployeeFilter.all;

  /// Applies this state to a loaded list: status filter, then text search,
  /// then sorting.
  ///
  /// Input: the full employee list from `EmployeeLoaded`. Output: a new list
  /// (the input is never mutated) containing the visible employees. Search
  /// matches name, designation, department or employee code, case-insensitively.
  List<Employee> applyTo(List<Employee> employees) {
    var visible = _applyStatusFilter(employees);
    visible = _applySearchQuery(visible);
    visible = _applySort(visible);

    return visible;
  }

  List<Employee> _applyStatusFilter(List<Employee> employees) {
    return switch (filter) {
      EmployeeFilter.all => employees,
      EmployeeFilter.highlighted =>
        employees.where((employee) => employee.isHighlighted).toList(),
      EmployeeFilter.active =>
        employees.where((employee) => employee.isActive).toList(),
      EmployeeFilter.inactive =>
        employees.where((employee) => !employee.isActive).toList(),
    };
  }

  List<Employee> _applySearchQuery(List<Employee> employees) {
    final query = searchQuery.toLowerCase();

    if (query.isEmpty) {
      return employees;
    }

    return employees
        .where(
          (employee) =>
              employee.name.toLowerCase().contains(query) ||
              employee.designation.toLowerCase().contains(query) ||
              employee.department.toLowerCase().contains(query) ||
              employee.employeeCode.toLowerCase().contains(query),
        )
        .toList();
  }

  List<Employee> _applySort(List<Employee> employees) {
    // Copy before sorting: sort() mutates in place, and the loaded list must
    // stay untouched (summaries and other filters read it too).
    final sorted = List<Employee>.of(employees);

    switch (sortOption) {
      case EmployeeSortOption.nameAscending:
        sorted.sort(
          (first, second) => first.name.toLowerCase().compareTo(
            second.name.toLowerCase(),
          ),
        );
      case EmployeeSortOption.nameDescending:
        sorted.sort(
          (first, second) => second.name.toLowerCase().compareTo(
            first.name.toLowerCase(),
          ),
        );
      case EmployeeSortOption.serviceDescending:
        sorted.sort(
          (first, second) => second.yearsOfService.compareTo(
            first.yearsOfService,
          ),
        );
      case EmployeeSortOption.joiningDateOldest:
        sorted.sort((first, second) => first.joiningDate.compareTo(second.joiningDate));
      case EmployeeSortOption.joiningDateNewest:
        sorted.sort((first, second) => second.joiningDate.compareTo(first.joiningDate));
    }

    return sorted;
  }

  /// Returns a copy with the same sort option but a different query/filter.
  EmployeeFilterState copyWith({
    String? searchQuery,
    EmployeeFilter? filter,
    EmployeeSortOption? sortOption,
  }) {
    return EmployeeFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      sortOption: sortOption ?? this.sortOption,
    );
  }

  @override
  List<Object?> get props => [searchQuery, filter, sortOption];
}
