import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:employee_management/core/errors/app_exception.dart';
import 'package:employee_management/features/employees/bloc/employee_bloc.dart';
import 'package:employee_management/features/employees/bloc/employee_event.dart';
import 'package:employee_management/features/employees/bloc/employee_state.dart';

import '../../../helpers/mocks.dart';
import '../../../helpers/sample_employees.dart';

void main() {
  late MockEmployeeRepository repository;

  setUp(() {
    repository = MockEmployeeRepository();
  });

  group('EmployeeBloc initial load', () {
    blocTest<EmployeeBloc, EmployeeState>(
      'emits [loading, loaded] when the repository succeeds',
      build: () {
        when(() => repository.fetchEmployees())
            .thenAnswer((_) async => sampleEmployees);

        return EmployeeBloc(employeeRepository: repository);
      },
      act: (bloc) => bloc.add(const EmployeeLoadRequested()),
      expect: () => [
        const EmployeeLoading(),
        isA<EmployeeLoaded>()
            .having((state) => state.employees, 'employees', sampleEmployees),
      ],
    );

    blocTest<EmployeeBloc, EmployeeState>(
      'emits [loading, empty] when the API returns no employees',
      build: () {
        when(() => repository.fetchEmployees()).thenAnswer((_) async => const []);

        return EmployeeBloc(employeeRepository: repository);
      },
      act: (bloc) => bloc.add(const EmployeeLoadRequested()),
      expect: () => [
        const EmployeeLoading(),
        isA<EmployeeEmpty>(),
      ],
    );

    blocTest<EmployeeBloc, EmployeeState>(
      'emits [loading, error] when the repository throws a typed exception',
      build: () {
        when(() => repository.fetchEmployees()).thenThrow(const NetworkException());

        return EmployeeBloc(employeeRepository: repository);
      },
      act: (bloc) => bloc.add(const EmployeeLoadRequested()),
      expect: () => [
        const EmployeeLoading(),
        isA<EmployeeError>()
            .having((state) => state.message, 'message', const NetworkException().message),
      ],
    );

    blocTest<EmployeeBloc, EmployeeState>(
      'emits [loading, error with a safe message] on an unexpected exception',
      build: () {
        // FormatException implements Exception but is not an AppException:
        // the safest path still applies.
        when(() => repository.fetchEmployees()).thenThrow(const FormatException('bad payload'));

        return EmployeeBloc(employeeRepository: repository);
      },
      act: (bloc) => bloc.add(const EmployeeLoadRequested()),
      expect: () => [
        const EmployeeLoading(),
        isA<EmployeeError>().having(
          (state) => state.message,
          'message',
          const ServerException().message,
        ),
      ],
    );
  });

  group('EmployeeBloc retry', () {
    blocTest<EmployeeBloc, EmployeeState>(
      'emits [loading, loaded] when retrying after an error',
      build: () {
        // The seeded error state represents the earlier, failed load; this
        // stub scripts the retry itself, which now succeeds.
        when(() => repository.fetchEmployees())
            .thenAnswer((_) async => sampleEmployees);

        return EmployeeBloc(employeeRepository: repository);
      },
      seed: () => const EmployeeError(message: 'The server is having trouble right now.'),
      act: (bloc) => bloc.add(const EmployeeRetryRequested()),
      expect: () => [
        const EmployeeLoading(),
        isA<EmployeeLoaded>()
            .having((state) => state.employees, 'employees', sampleEmployees),
      ],
    );
  });

  group('EmployeeBloc refresh', () {
    blocTest<EmployeeBloc, EmployeeState>(
      'keeps content and emits only the new loaded state',
      build: () {
        when(() => repository.fetchEmployees())
            .thenAnswer((_) async => sampleEmployees);

        return EmployeeBloc(employeeRepository: repository);
      },
      seed: () => EmployeeLoaded(
        employees: sampleEmployees.take(1).toList(),
        syncedAt: DateTime(2026, 1, 1),
      ),
      act: (bloc) => bloc.add(const EmployeeRefreshRequested()),
      expect: () => [
        // No EmployeeLoading first: pull-to-refresh must not blank the list.
        isA<EmployeeLoaded>()
            .having((state) => state.employees, 'employees', sampleEmployees),
      ],
    );

    blocTest<EmployeeBloc, EmployeeState>(
      'emits an error state when a refresh fails',
      build: () {
        when(() => repository.fetchEmployees()).thenThrow(const RateLimitException());

        return EmployeeBloc(employeeRepository: repository);
      },
      seed: () => EmployeeLoaded(
        employees: sampleEmployees,
        syncedAt: DateTime(2026, 1, 1),
      ),
      act: (bloc) => bloc.add(const EmployeeRefreshRequested()),
      expect: () => [
        isA<EmployeeError>().having(
          (state) => state.message,
          'message',
          const RateLimitException().message,
        ),
      ],
    );

    blocTest<EmployeeBloc, EmployeeState>(
      'emits a distinct loaded state for identical data (syncedAt differs)',
      // bloc skips states equal to the current one; the fresh syncedAt in
      // EmployeeLoaded guarantees a refresh of unchanged data still notifies
      // listeners so RefreshIndicator.onRefresh futures complete.
      build: () {
        when(() => repository.fetchEmployees())
            .thenAnswer((_) async => sampleEmployees);

        return EmployeeBloc(employeeRepository: repository);
      },
      seed: () => EmployeeLoaded(
        employees: sampleEmployees,
        syncedAt: DateTime(2026, 1, 1),
      ),
      act: (bloc) => bloc.add(const EmployeeRefreshRequested()),
      expect: () => [
        isA<EmployeeLoaded>()
            .having((state) => state.syncedAt, 'syncedAt', isNot(DateTime(2026, 1, 1))),
      ],
    );
  });
}
