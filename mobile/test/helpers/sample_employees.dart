// Fixed employee fixtures used by the whole mobile test suite.
//
// Values are hand-picked and frozen (no DateTime.now()) so every test is
// deterministic regardless of when it runs - mirroring the backend tests,
// which freeze Carbon (SPEC.md §13). The same employees are used by unit,
// bloc and widget tests for one shared mental model.
library;

import 'package:flutter/material.dart';

import 'package:employee_management/features/employees/models/employee_filter.dart';
import 'package:employee_management/features/employees/models/employee_model.dart';
import 'package:employee_management/features/employees/models/employee_sort_option.dart';

/// A green-highlighted veteran: active, 10 completed years.
final Employee highlightedVeteran = Employee(
  id: 1,
  employeeCode: 'EMP-1001',
  name: 'Aarav Sharma',
  email: 'aarav.sharma@nimbusforge.in',
  designation: 'Senior Software Engineer',
  department: 'Engineering',
  joiningDate: DateTime(2016, 6, 15),
  isActive: true,
  isHighlighted: true,
  yearsOfService: 10,
);

/// The boundary case: active, exactly 5 completed years - NOT highlighted
/// (the rule is strictly "more than 5 years"; SPEC.md §5.2).
final Employee exactlyFiveYears = Employee(
  id: 2,
  employeeCode: 'EMP-1002',
  name: 'Divya Krishnan',
  email: 'divya.krishnan@nimbusforge.in',
  designation: 'Financial Analyst',
  department: 'Finance',
  joiningDate: DateTime(2021, 6, 15),
  isActive: true,
  isHighlighted: false,
  yearsOfService: 5,
);

/// Long tenure but inactive: the status chip wins, never highlighted.
final Employee inactiveVeteran = Employee(
  id: 3,
  employeeCode: 'EMP-1003',
  name: 'Deepak Chauhan',
  email: 'deepak.chauhan@nimbusforge.in',
  designation: 'Engineering Manager',
  department: 'Engineering',
  joiningDate: DateTime(2018, 6, 15),
  isActive: false,
  isHighlighted: false,
  yearsOfService: 8,
);

/// A recent joiner: active, under 5 years.
final Employee recentJoiner = Employee(
  id: 4,
  employeeCode: 'EMP-1004',
  name: 'Kavya Reddy',
  email: 'kavya.reddy@nimbusforge.in',
  designation: 'HR Executive',
  department: 'Human Resources',
  joiningDate: DateTime(2025, 6, 15),
  isActive: true,
  isHighlighted: false,
  yearsOfService: 1,
);

/// A leap-day joiner, active and well past 5 years - highlighted.
final Employee leapDayJoiner = Employee(
  id: 5,
  employeeCode: 'EMP-1005',
  name: 'Vikram Singh',
  email: 'vikram.singh@nimbusforge.in',
  designation: 'Staff Engineer',
  department: 'Engineering',
  joiningDate: DateTime(2020, 2, 29),
  isActive: true,
  isHighlighted: true,
  yearsOfService: 6,
);

/// The standard fixture list: 5 employees, 4 active, 1 inactive, 2 highlighted.
final List<Employee> sampleEmployees = [
  highlightedVeteran,
  exactlyFiveYears,
  inactiveVeteran,
  recentJoiner,
  leapDayJoiner,
];

/// Raw JSON for one employee, matching the API contract key-for-key.
///
/// Defaults mirror [highlightedVeteran]; tests override individual fields.
Map<String, dynamic> rawEmployeeJson({
  int id = 1,
  String employeeCode = 'EMP-1001',
  String name = 'Aarav Sharma',
  String email = 'aarav.sharma@nimbusforge.in',
  String designation = 'Senior Software Engineer',
  String department = 'Engineering',
  String joiningDate = '2016-06-15',
  bool isActive = true,
  bool isHighlighted = true,
  int yearsOfService = 10,
}) {
  return <String, dynamic>{
    'id': id,
    'employee_code': employeeCode,
    'name': name,
    'email': email,
    'designation': designation,
    'department': department,
    'joining_date': joiningDate,
    'is_active': isActive,
    'is_highlighted': isHighlighted,
    'years_of_service': yearsOfService,
  };
}

/// A full success envelope as the Laravel API returns it (docs/API.md).
Map<String, dynamic> apiSuccessEnvelope(
  List<Map<String, dynamic>> employees,
) {
  return <String, dynamic>{
    'success': true,
    'message': 'Employees fetched successfully.',
    'data': employees,
    'meta': <String, dynamic>{'total': employees.length},
  };
}

/// Sample raw envelope built from [rawEmployeeJson] rows.
Map<String, dynamic> sampleApiEnvelope() {
  return apiSuccessEnvelope([
    rawEmployeeJson(),
    rawEmployeeJson(
      id: 2,
      employeeCode: 'EMP-1002',
      name: 'Divya Krishnan',
      email: 'divya.krishnan@nimbusforge.in',
      designation: 'Financial Analyst',
      department: 'Finance',
      joiningDate: '2021-06-15',
      isActive: true,
      isHighlighted: false,
      yearsOfService: 5,
    ),
  ]);
}

/// Default sort option used when a test wants the app's initial filter state.
final EmployeeSortOption defaultSortOption = EmployeeSortOption.nameAscending;

/// Default filter used when a test wants the app's initial filter state.
final EmployeeFilter defaultFilter = EmployeeFilter.all;

/// Convenience for tests that need a Material [TextScaler] value.
final TextScaler defaultTextScaler = TextScaler.noScaling;
