import 'package:equatable/equatable.dart';

import '../models/employee_model.dart';

/// States of the employee data lifecycle (SPEC.md §7).
///
/// Exactly the five the spec calls for: initial, loading, loaded, empty and
/// error. `EmployeeLoaded`/`EmployeeEmpty` carry [syncedAt] - when the
/// snapshot was fetched - which also guarantees every successful fetch emits
/// a distinct state, so `RefreshIndicator.onRefresh` futures always complete
/// even when the data is unchanged.
sealed class EmployeeState extends Equatable {
  /// Creates the state.
  const EmployeeState();

  @override
  List<Object?> get props => [];
}

/// Before anything has been requested; the screen immediately triggers a load.
final class EmployeeInitial extends EmployeeState {
  /// Creates the state.
  const EmployeeInitial();
}

/// A blocking fetch is running; the screen shows the shimmer placeholders.
final class EmployeeLoading extends EmployeeState {
  /// Creates the state.
  const EmployeeLoading();
}

/// A successful fetch with at least one employee.
final class EmployeeLoaded extends EmployeeState {
  /// Creates the state with the snapshot and its fetch time.
  const EmployeeLoaded({required this.employees, required this.syncedAt});

  /// All employees exactly as returned by the API.
  final List<Employee> employees;

  /// When this snapshot was fetched. Its main job is state distinctness: two
  /// fetches of identical data still produce different states, so a
  /// `RefreshIndicator.onRefresh` future always completes even when the data
  /// is unchanged (bloc skips states equal to the current one).
  final DateTime syncedAt;

  @override
  List<Object?> get props => [employees, syncedAt];
}

/// A successful fetch that returned zero employees.
final class EmployeeEmpty extends EmployeeState {
  /// Creates the state with its fetch time.
  const EmployeeEmpty({required this.syncedAt});

  /// When the (empty) snapshot was fetched.
  final DateTime syncedAt;

  @override
  List<Object?> get props => [syncedAt];
}

/// The fetch failed; the screen shows the error view with Retry.
final class EmployeeError extends EmployeeState {
  /// Creates the state with the user-facing failure message.
  const EmployeeError({required this.message});

  /// Ready-to-display explanation from the [AppException] that occurred.
  final String message;

  @override
  List<Object?> get props => [message];
}
