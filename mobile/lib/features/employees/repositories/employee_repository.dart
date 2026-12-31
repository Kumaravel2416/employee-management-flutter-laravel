import '../../../core/errors/app_exception.dart';
import '../models/employee_model.dart';
import '../services/employee_api_service.dart';

/// Repository boundary between the employees feature and the data source.
///
/// The bloc layer depends on this class, not on `EmployeeApiService`, so the
/// API can be swapped, decorated or memoised later (e.g. adding an offline
/// cache) without touching any ViewModel. Today it delegates one-to-one -
/// the thinnest honest implementation - and that seam is exactly what the
/// bloc tests mock.
///
/// Unit tested in `test/features/employees/repositories/employee_repository_test.dart`.
class EmployeeRepository {
  /// Creates the repository with its API service.
  EmployeeRepository({required EmployeeApiService apiService}) : _apiService = apiService;

  final EmployeeApiService _apiService;

  /// Returns every employee from the backend.
  ///
  /// Output: the parsed list, or the [AppException] the service produced
  /// (transport, auth, rate-limit, server or parse failures). Declared async
  /// so a synchronous throw inside the service surfaces as a Future error
  /// instead of escaping synchronously through the repository boundary.
  Future<List<Employee>> fetchEmployees() async {
    return _apiService.fetchEmployees();
  }
}
