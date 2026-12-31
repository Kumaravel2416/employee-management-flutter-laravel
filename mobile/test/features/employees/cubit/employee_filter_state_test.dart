import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/features/employees/cubit/employee_filter_state.dart';
import 'package:employee_management/features/employees/models/employee_filter.dart';
import 'package:employee_management/features/employees/models/employee_sort_option.dart';

import '../../../helpers/sample_employees.dart';

void main() {
  group('EmployeeFilterState.applyTo - status filter', () {
    test('default state keeps every employee (sorted by name)', () {
      const state = EmployeeFilterState();

      final visible = state.applyTo(sampleEmployees);

      expect(visible, hasLength(5));
      // Name ascending: Aarav, Deepak, Divya, Kavya, Vikram.
      expect(visible.map((employee) => employee.id), [1, 3, 2, 4, 5]);
    });

    test('highlighted filter keeps only green-flagged employees', () {
      const state = EmployeeFilterState(filter: EmployeeFilter.highlighted);

      final visible = state.applyTo(sampleEmployees);

      expect(visible.map((employee) => employee.id), [1, 5]);
    });

    test('active filter keeps only active employees', () {
      const state = EmployeeFilterState(filter: EmployeeFilter.active);

      final visible = state.applyTo(sampleEmployees);

      expect(visible.map((employee) => employee.id), [1, 2, 4, 5]);
    });

    test('inactive filter keeps only inactive employees', () {
      const state = EmployeeFilterState(filter: EmployeeFilter.inactive);

      final visible = state.applyTo(sampleEmployees);

      expect(visible.map((employee) => employee.id), [3]);
    });
  });

  group('EmployeeFilterState.applyTo - search', () {
    test('matches a name case-insensitively', () {
      const state = EmployeeFilterState(searchQuery: 'AARAV');

      expect(state.applyTo(sampleEmployees).map((employee) => employee.id), [1]);
    });

    test('matches a department', () {
      const state = EmployeeFilterState(searchQuery: 'finance');

      expect(state.applyTo(sampleEmployees).map((employee) => employee.id), [2]);
    });

    test('matches a designation', () {
      const state = EmployeeFilterState(searchQuery: 'analyst');

      expect(state.applyTo(sampleEmployees).map((employee) => employee.id), [2]);
    });

    test('matches an employee code', () {
      const state = EmployeeFilterState(searchQuery: 'emp-1005');

      expect(state.applyTo(sampleEmployees).map((employee) => employee.id), [5]);
    });

    test('matches several employees on a shared term', () {
      const state = EmployeeFilterState(searchQuery: 'engineer');

      final visible = state.applyTo(sampleEmployees);

      // Aarav (designation), Deepak (designation/department), Vikram (both).
      expect(visible.map((employee) => employee.id), [1, 3, 5]);
    });

    test('returns nothing when no field matches', () {
      const state = EmployeeFilterState(searchQuery: 'zebra');

      expect(state.applyTo(sampleEmployees), isEmpty);
    });
  });

  group('EmployeeFilterState.applyTo - combined', () {
    test('status filter and search apply together', () {
      const state = EmployeeFilterState(
        filter: EmployeeFilter.inactive,
        searchQuery: 'engineering',
      );

      expect(state.applyTo(sampleEmployees).map((employee) => employee.id), [3]);
    });
  });

  group('EmployeeFilterState.applyTo - sorting', () {
    test('nameDescending reverses the name order', () {
      const state = EmployeeFilterState(sortOption: EmployeeSortOption.nameDescending);

      expect(state.applyTo(sampleEmployees).map((employee) => employee.id), [5, 4, 2, 3, 1]);
    });

    test('serviceDescending orders by completed years', () {
      const state = EmployeeFilterState(sortOption: EmployeeSortOption.serviceDescending);

      // Years: 10, 8, 6, 5, 1.
      expect(state.applyTo(sampleEmployees).map((employee) => employee.id), [1, 3, 5, 2, 4]);
    });

    test('joiningDateOldest orders by earliest joining date', () {
      const state = EmployeeFilterState(sortOption: EmployeeSortOption.joiningDateOldest);

      // 2016, 2018, Feb 2020, Jun 2021, 2025.
      expect(state.applyTo(sampleEmployees).map((employee) => employee.id), [1, 3, 5, 2, 4]);
    });

    test('joiningDateNewest orders by latest joining date', () {
      const state = EmployeeFilterState(sortOption: EmployeeSortOption.joiningDateNewest);

      expect(state.applyTo(sampleEmployees).map((employee) => employee.id), [4, 2, 5, 3, 1]);
    });

    test('sorting never mutates the input list', () {
      const state = EmployeeFilterState(sortOption: EmployeeSortOption.serviceDescending);

      final visible = state.applyTo(sampleEmployees);

      expect(visible.first.id, 1);
      // The original const list still holds its original order.
      expect(sampleEmployees.map((employee) => employee.id), [1, 2, 3, 4, 5]);
    });
  });

  group('EmployeeFilterState flags and copying', () {
    test('hasActiveFilters is false only for the default state', () {
      expect(const EmployeeFilterState().hasActiveFilters, isFalse);
      expect(
        const EmployeeFilterState(searchQuery: 'x').hasActiveFilters,
        isTrue,
      );
      expect(
        const EmployeeFilterState(filter: EmployeeFilter.active).hasActiveFilters,
        isTrue,
      );
      // The sort choice alone is not a "filter".
      expect(
        const EmployeeFilterState(sortOption: EmployeeSortOption.nameDescending)
            .hasActiveFilters,
        isFalse,
      );
    });

    test('copyWith replaces only the given fields', () {
      const base = EmployeeFilterState(
        searchQuery: 'eng',
        filter: EmployeeFilter.active,
        sortOption: EmployeeSortOption.serviceDescending,
      );

      expect(base.copyWith(searchQuery: '').searchQuery, '');
      expect(base.copyWith(searchQuery: '').filter, EmployeeFilter.active);
      expect(
        base.copyWith(sortOption: EmployeeSortOption.nameAscending).sortOption,
        EmployeeSortOption.nameAscending,
      );
    });
  });
}
