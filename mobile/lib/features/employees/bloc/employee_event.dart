import 'package:equatable/equatable.dart';

/// Events driving the employee data lifecycle (SPEC.md FR-7, FR-8).
///
/// Three intents, one per user action: initial load, pull-to-refresh and
/// retry after an error. Handled by `EmployeeBloc`.
sealed class EmployeeEvent extends Equatable {
  /// Creates the event (const-friendly for equality in tests).
  const EmployeeEvent();

  @override
  List<Object?> get props => [];
}

/// Initial fetch, emitted once when the screen is first built.
final class EmployeeLoadRequested extends EmployeeEvent {
  /// Creates the event.
  const EmployeeLoadRequested();
}

/// Pull-to-refresh: fetch again while keeping the current content on screen
/// (no loading state is emitted, so the list does not flash away).
final class EmployeeRefreshRequested extends EmployeeEvent {
  /// Creates the event.
  const EmployeeRefreshRequested();
}

/// Retry from the error view; behaves like a fresh load.
final class EmployeeRetryRequested extends EmployeeEvent {
  /// Creates the event.
  const EmployeeRetryRequested();
}
