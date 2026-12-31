import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/employee_filter.dart';
import '../models/employee_sort_option.dart';
import 'employee_filter_state.dart';

/// ViewModel for search, status filter and sorting.
///
/// Holds only [EmployeeFilterState]; applying the state to the loaded list
/// happens in the view via `state.applyTo(...)`, so this cubit never needs
/// the data itself. That split keeps filtering instant (pure, in-memory) and
/// the cubit trivially testable
/// (`test/features/employees/cubit/employee_filter_cubit_test.dart`).
class EmployeeFilterCubit extends Cubit<EmployeeFilterState> {
  /// Creates the cubit with default (unfiltered, name A-Z) state.
  EmployeeFilterCubit() : super(const EmployeeFilterState());

  /// Updates the search query; whitespace is trimmed (SPEC.md §13.7).
  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query.trim()));
  }

  /// Selects a status filter chip.
  void setFilter(EmployeeFilter filter) {
    emit(state.copyWith(filter: filter));
  }

  /// Selects a sort option from the menu.
  void setSortOption(EmployeeSortOption sortOption) {
    emit(state.copyWith(sortOption: sortOption));
  }

  /// Clears the query and filter (but not the sort choice); wired to the
  /// "Clear filters" action on the no-results empty state.
  void resetFilters() {
    emit(
      EmployeeFilterState(
        searchQuery: '',
        filter: EmployeeFilter.all,
        sortOption: state.sortOption,
      ),
    );
  }
}
