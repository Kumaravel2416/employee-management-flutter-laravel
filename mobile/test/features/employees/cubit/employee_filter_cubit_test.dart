import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/features/employees/cubit/employee_filter_cubit.dart';
import 'package:employee_management/features/employees/cubit/employee_filter_state.dart';
import 'package:employee_management/features/employees/models/employee_filter.dart';
import 'package:employee_management/features/employees/models/employee_sort_option.dart';

void main() {
  group('EmployeeFilterCubit', () {
    test('starts with the default state: empty query, all, name A-Z', () {
      final cubit = EmployeeFilterCubit();

      expect(cubit.state.searchQuery, '');
      expect(cubit.state.filter, EmployeeFilter.all);
      expect(cubit.state.sortOption, EmployeeSortOption.nameAscending);
      expect(cubit.state.hasActiveFilters, isFalse);
    });

    blocTest<EmployeeFilterCubit, EmployeeFilterState>(
      'setSearchQuery stores the trimmed query',
      build: EmployeeFilterCubit.new,
      act: (cubit) => cubit.setSearchQuery('  Aarav  '),
      expect: () => const [EmployeeFilterState(searchQuery: 'Aarav')],
    );

    blocTest<EmployeeFilterCubit, EmployeeFilterState>(
      'setSearchQuery updates an existing query without touching the rest',
      build: EmployeeFilterCubit.new,
      seed: () => const EmployeeFilterState(
        filter: EmployeeFilter.inactive,
        sortOption: EmployeeSortOption.serviceDescending,
      ),
      act: (cubit) => cubit.setSearchQuery('eng'),
      expect: () => const [
        EmployeeFilterState(
          searchQuery: 'eng',
          filter: EmployeeFilter.inactive,
          sortOption: EmployeeSortOption.serviceDescending,
        ),
      ],
    );

    blocTest<EmployeeFilterCubit, EmployeeFilterState>(
      'setFilter selects a status filter',
      build: EmployeeFilterCubit.new,
      act: (cubit) => cubit.setFilter(EmployeeFilter.highlighted),
      expect: () => const [
        EmployeeFilterState(filter: EmployeeFilter.highlighted),
      ],
    );

    blocTest<EmployeeFilterCubit, EmployeeFilterState>(
      'setSortOption selects a sort option',
      build: EmployeeFilterCubit.new,
      act: (cubit) => cubit.setSortOption(EmployeeSortOption.joiningDateNewest),
      expect: () => const [
        EmployeeFilterState(sortOption: EmployeeSortOption.joiningDateNewest),
      ],
    );

    blocTest<EmployeeFilterCubit, EmployeeFilterState>(
      'resetFilters clears the query and filter but keeps the sort choice',
      build: EmployeeFilterCubit.new,
      seed: () => const EmployeeFilterState(
        searchQuery: 'aarav',
        filter: EmployeeFilter.inactive,
        sortOption: EmployeeSortOption.joiningDateNewest,
      ),
      act: (cubit) => cubit.resetFilters(),
      expect: () => const [
        EmployeeFilterState(sortOption: EmployeeSortOption.joiningDateNewest),
      ],
    );
  });
}
