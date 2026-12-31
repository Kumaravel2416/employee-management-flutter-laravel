import 'package:dio/dio.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/exception_mapper.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/employee_model.dart';

/// Data-source that talks to the Laravel employees endpoint.
///
/// Layer: called only by `EmployeeRepository`, never by a screen (the chain
/// is Screen -> Bloc -> Repository -> Service -> Controller; see
/// docs/ARCHITECTURE.md). It owns transport concerns: URL, error mapping and
/// response-envelope parsing.
///
/// Unit tested in `test/features/employees/services/employee_api_service_test.dart`.
class EmployeeApiService {
  /// Creates the service with the shared Dio client from `injection.dart`.
  EmployeeApiService({required Dio dio}) : _dio = dio;

  final Dio _dio;

  /// GET /api/v1/employees - fetch every employee.
  ///
  /// Request: no body; X-API-Key is attached by `ApiKeyInterceptor`,
  /// Accept: application/json by the Dio base options.
  ///
  /// Response (200): `{success: true, message, data: Employee[], meta: {total}}`
  /// (docs/API.md). Errors: 401 missing/wrong key, 429 rate limited,
  /// 5xx server error - all as the documented `{success: false, message}`
  /// envelope with the matching HTTP status.
  ///
  /// Output: the parsed employee list. Throws [UnauthorizedException],
  /// [RateLimitException], [ServerException], [NetworkException] or
  /// [ParseException] - never a raw [DioException].
  Future<List<Employee>> fetchEmployees() async {
    try {
      final response = await _dio.get<dynamic>(employeesEndpoint);

      return _parseSuccessEnvelope(response.data);
    } on DioException catch (error) {
      throw mapDioExceptionToAppException(error);
    }
  }

  /// Validates the success envelope and parses the `data` array.
  ///
  /// Defensive by design: the API is versioned but clients drift, so any
  /// deviation from the documented shape becomes a [ParseException] instead
  /// of a silent runtime crash deeper in the UI.
  List<Employee> _parseSuccessEnvelope(dynamic body) {
    if (body is! Map<String, dynamic>) {
      throw const ParseException('The response body is not a JSON object.');
    }

    if (body['success'] is! bool || body['success'] as bool != true) {
      final message = body['message'];

      if (message is String && message.isNotEmpty) {
        throw ServerException(message);
      }

      throw const ServerException();
    }

    final data = body['data'];

    if (data is! List) {
      throw const ParseException('The response "data" is not a list.');
    }

    final employees = <Employee>[];

    for (final item in data) {
      if (item is! Map<String, dynamic>) {
        throw const ParseException('An employee entry is not a JSON object.');
      }

      employees.add(Employee.fromJson(item));
    }

    return employees;
  }
}
