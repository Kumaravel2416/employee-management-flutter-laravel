/// Status filter options for the employee list (SPEC.md FR-5).
///
/// The enum order doubles as chip order on screen. UI labels live in the
/// [label] extension so widgets and tests share one spelling.
library;

/// How the list can be filtered by employment status.
enum EmployeeFilter {
  /// Every employee.
  all,

  /// Only green-highlighted employees (active, > 5 years).
  highlighted,

  /// Only active employees.
  active,

  /// Only inactive employees.
  inactive,
}

/// Human labels for [EmployeeFilter], shown on the filter chips.
extension EmployeeFilterLabel on EmployeeFilter {
  /// Short label used by the chips.
  String get label {
    return switch (this) {
      EmployeeFilter.all => 'All',
      EmployeeFilter.highlighted => 'Highlighted',
      EmployeeFilter.active => 'Active',
      EmployeeFilter.inactive => 'Inactive',
    };
  }
}
