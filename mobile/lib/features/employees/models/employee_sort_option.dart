/// Sort options for the employee list (SPEC.md FR-6).
///
/// The enum values are stable identifiers (used by the sort menu and cubit
/// state); labels live in the [label] extension so the UI and tests agree.
library;

/// How the employee list can be sorted.
enum EmployeeSortOption {
  /// Name from A to Z (default).
  nameAscending,

  /// Name from Z to A.
  nameDescending,

  /// Most completed years of service first.
  serviceDescending,

  /// Earliest joining date first.
  joiningDateOldest,

  /// Latest joining date first.
  joiningDateNewest,
}

/// Human labels for [EmployeeSortOption], shown in the sort menu.
extension EmployeeSortOptionLabel on EmployeeSortOption {
  /// Short label used by the popup menu.
  String get label {
    return switch (this) {
      EmployeeSortOption.nameAscending => 'Name (A\u2013Z)',
      EmployeeSortOption.nameDescending => 'Name (Z\u2013A)',
      EmployeeSortOption.serviceDescending => 'Longest service',
      EmployeeSortOption.joiningDateOldest => 'Oldest joiner',
      EmployeeSortOption.joiningDateNewest => 'Newest joiner',
    };
  }
}
