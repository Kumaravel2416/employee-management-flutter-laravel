import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:employee_management/core/errors/app_exception.dart';
import 'package:employee_management/features/employees/repositories/employee_repository.dart';

import '../../../helpers/mocks.dart';
import '../../../helpers/sample_employees.dart';

void main() {
  late MockEmployeeApiService apiService;
  late EmployeeRepository repository;

  setUp(() {
    apiService = MockEmployeeApiService();
    repository = EmployeeRepository(apiService: apiService);
  });

  group('EmployeeRepository.fetchEmployees', () {
    test('delegates to the API service and returns its employees', () async {
      when(() => apiService.fetchEmployees())
          .thenAnswer((_) async => sampleEmployees);

      final employees = await repository.fetchEmployees();

      expect(employees, sampleEmployees);
      verify(() => apiService.fetchEmployees()).called(1);
    });

    test('propagates typed exceptions from the service untouched', () async {
      when(() => apiService.fetchEmployees()).thenThrow(const NetworkException());

      await expectLater(
        repository.fetchEmployees(),
        throwsA(
          isA<NetworkException>().having(
            (error) => error.message,
            'message',
            const NetworkException().message,
          ),
        ),
      );
    });
  });
}
