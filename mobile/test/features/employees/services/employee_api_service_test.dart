import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:employee_management/core/errors/app_exception.dart';
import 'package:employee_management/core/network/api_endpoints.dart';
import 'package:employee_management/features/employees/models/employee_model.dart';
import 'package:employee_management/features/employees/services/employee_api_service.dart';

import '../../../helpers/mocks.dart';
import '../../../helpers/sample_employees.dart';

void main() {
  late MockDio dio;
  late EmployeeApiService apiService;

  setUp(() {
    dio = MockDio();
    apiService = EmployeeApiService(dio: dio);
  });

  /// Builds a 200 response carrying [body] for the employees endpoint.
  Response<dynamic> successResponse(dynamic body) {
    return Response<dynamic>(
      requestOptions: RequestOptions(path: employeesEndpoint),
      statusCode: 200,
      data: body,
    );
  }

  group('EmployeeApiService.fetchEmployees', () {
    test('returns parsed employees for a valid success envelope', () async {
      when(() => dio.get<dynamic>(employeesEndpoint))
          .thenAnswer((_) async => successResponse(sampleApiEnvelope()));

      final employees = await apiService.fetchEmployees();

      expect(employees, hasLength(2));
      expect(employees.first, isA<Employee>());
      expect(employees.first.name, 'Aarav Sharma');
      expect(employees.first.isHighlighted, isTrue);
      verify(() => dio.get<dynamic>(employeesEndpoint)).called(1);
    });

    test('returns an empty list when the API reports zero employees', () async {
      when(() => dio.get<dynamic>(employeesEndpoint))
          .thenAnswer((_) async => successResponse(apiSuccessEnvelope([])));

      final employees = await apiService.fetchEmployees();

      expect(employees, isEmpty);
    });

    test('throws ServerException carrying the message when success is false', () async {
      final envelope = <String, dynamic>{
        'success': false,
        'message': 'Employees are temporarily unavailable.',
      };
      when(() => dio.get<dynamic>(employeesEndpoint))
          .thenAnswer((_) async => successResponse(envelope));

      await expectLater(
        apiService.fetchEmployees(),
        throwsA(
          isA<ServerException>().having(
            (error) => error.message,
            'message',
            'Employees are temporarily unavailable.',
          ),
        ),
      );
    });

    test('throws ParseException when data is not a list', () async {
      when(() => dio.get<dynamic>(employeesEndpoint)).thenAnswer(
        (_) async => successResponse(<String, dynamic>{
          'success': true,
          'message': 'ok',
          'data': 'unexpected',
          'meta': <String, dynamic>{'total': 0},
        }),
      );

      await expectLater(
        apiService.fetchEmployees(),
        throwsA(isA<ParseException>()),
      );
    });

    test('throws ParseException when an entry is not a JSON object', () async {
      when(() => dio.get<dynamic>(employeesEndpoint)).thenAnswer(
        (_) async => successResponse(<String, dynamic>{
          'success': true,
          'message': 'ok',
          'data': <dynamic>['not-an-object'],
          'meta': <String, dynamic>{'total': 1},
        }),
      );

      await expectLater(
        apiService.fetchEmployees(),
        throwsA(isA<ParseException>()),
      );
    });

    test('maps a 401 DioException to UnauthorizedException', () async {
      final dioException = DioException(
        requestOptions: RequestOptions(path: employeesEndpoint),
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: RequestOptions(path: employeesEndpoint),
          statusCode: 401,
          data: <String, dynamic>{'success': false, 'message': 'API key is invalid.'},
        ),
      );
      when(() => dio.get<dynamic>(employeesEndpoint)).thenThrow(dioException);

      await expectLater(
        apiService.fetchEmployees(),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('maps a timeout DioException to NetworkException', () async {
      when(() => dio.get<dynamic>(employeesEndpoint)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: employeesEndpoint),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      await expectLater(
        apiService.fetchEmployees(),
        throwsA(isA<NetworkException>()),
      );
    });
  });
}
