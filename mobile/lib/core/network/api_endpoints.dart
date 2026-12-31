/// API path constants matching the Laravel routes (docs/API.md).
///
/// A single source of truth for endpoint strings so a typo cannot silently
/// produce a 404; used by [EmployeeApiService].
library;

/// GET - list every employee with computed `is_highlighted` flags.
const String employeesEndpoint = '/api/v1/employees';
