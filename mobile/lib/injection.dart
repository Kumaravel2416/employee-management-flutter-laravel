import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import 'core/config/app_environment.dart' as environment;
import 'core/network/api_client.dart';
import 'core/theme/cubit/theme_cubit.dart';
import 'features/employees/bloc/employee_bloc.dart';
import 'features/employees/cubit/employee_filter_cubit.dart';
import 'features/employees/repositories/employee_repository.dart';
import 'features/employees/services/employee_api_service.dart';

/// Service-locator wiring for the whole app.
///
/// Registering dependencies in one place keeps construction explicit and
/// swappable: widget tests call `getIt.reset()` and register mocks for the
/// same types, so the screen code never changes between production and tests.
///
/// ViewModels: [EmployeeBloc] and [EmployeeFilterCubit] are factories (a
/// fresh instance per screen); [ThemeCubit] is a singleton because the theme
/// outlives the screen.
final GetIt getIt = GetIt.instance;

/// Registers every dependency; awaited once in `main()`.
Future<void> configureDependencies() async {
  getIt
    ..registerLazySingleton<Dio>(
      () => createApiClient(
        baseUrl: environment.apiBaseUrl,
        apiKey: environment.apiKey,
      ),
    )
    ..registerLazySingleton<EmployeeApiService>(
      () => EmployeeApiService(dio: getIt<Dio>()),
    )
    ..registerLazySingleton<EmployeeRepository>(
      () => EmployeeRepository(apiService: getIt<EmployeeApiService>()),
    )
    ..registerLazySingleton<ThemeCubit>(ThemeCubit.new)
    ..registerFactory<EmployeeBloc>(
      () => EmployeeBloc(employeeRepository: getIt<EmployeeRepository>()),
    )
    ..registerFactory<EmployeeFilterCubit>(EmployeeFilterCubit.new);
}
