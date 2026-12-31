import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_exception.dart';
import '../repositories/employee_repository.dart';
import 'employee_event.dart';
import 'employee_state.dart';

/// ViewModel owning the employee data lifecycle.
///
/// MVVM position: the Model layer is the repository (plus models); this bloc
/// is the ViewModel the screen renders. It never imports Dio or any widget -
/// the only dependency is [EmployeeRepository], which keeps it trivially
/// testable with a mocktail double.
///
/// States follow SPEC.md §7: load/retry emit [EmployeeLoading] first;
/// refresh deliberately does not, so pull-to-refresh keeps the current list
/// on screen until new data (or an error) arrives.
///
/// Tested in `test/features/employees/bloc/employee_bloc_test.dart`.
class EmployeeBloc extends Bloc<EmployeeEvent, EmployeeState> {
  /// Creates the bloc with its repository, starting in [EmployeeInitial].
  EmployeeBloc({required EmployeeRepository employeeRepository})
    : _employeeRepository = employeeRepository,
      super(const EmployeeInitial()) {
    on<EmployeeLoadRequested>(_onLoadRequested);
    on<EmployeeRetryRequested>(_onRetryRequested);
    on<EmployeeRefreshRequested>(_onRefreshRequested);
  }

  final EmployeeRepository _employeeRepository;

  Future<void> _onLoadRequested(
    EmployeeLoadRequested event,
    Emitter<EmployeeState> emit,
  ) {
    return _fetchAndEmit(emit, showLoadingState: true);
  }

  Future<void> _onRetryRequested(
    EmployeeRetryRequested event,
    Emitter<EmployeeState> emit,
  ) {
    return _fetchAndEmit(emit, showLoadingState: true);
  }

  Future<void> _onRefreshRequested(
    EmployeeRefreshRequested event,
    Emitter<EmployeeState> emit,
  ) {
    return _fetchAndEmit(emit, showLoadingState: false);
  }

  /// Runs one fetch and emits the resulting state.
  ///
  /// [showLoadingState] is true for load/retry (shimmer placeholders are
  /// appropriate) and false for refresh (the current content stays visible
  /// under the pull-to-refresh spinner).
  Future<void> _fetchAndEmit(
    Emitter<EmployeeState> emit, {
    required bool showLoadingState,
  }) async {
    if (showLoadingState) {
      emit(const EmployeeLoading());
    }

    try {
      final employees = await _employeeRepository.fetchEmployees();
      final syncedAt = DateTime.now();

      if (employees.isEmpty) {
        emit(EmployeeEmpty(syncedAt: syncedAt));
      } else {
        emit(EmployeeLoaded(employees: employees, syncedAt: syncedAt));
      }
    } on AppException catch (error) {
      emit(EmployeeError(message: error.message));
    } on Exception {
      // Any non-AppException is a programming bug; the user still gets a
      // safe, actionable message rather than a crash.
      emit(EmployeeError(message: const ServerException().message));
    }
  }
}
