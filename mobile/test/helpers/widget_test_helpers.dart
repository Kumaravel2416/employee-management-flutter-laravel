// Shared plumbing for widget tests: getIt wiring and surface sizing.
//
// Tests inject a mocked or scripted [EmployeeRepository] through the same
// `getIt` registrations the production app uses, then pump the real root
// widget - so every test exercises the full View -> ViewModel -> Model chain
// with only the network boundary faked.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/core/theme/cubit/theme_cubit.dart';
import 'package:employee_management/features/employees/bloc/employee_bloc.dart';
import 'package:employee_management/features/employees/cubit/employee_filter_cubit.dart';
import 'package:employee_management/features/employees/repositories/employee_repository.dart';
import 'package:employee_management/injection.dart';
import 'package:employee_management/main.dart';

/// Pumps the real app with [employeeRepository] injected into `getIt`.
///
/// Call inside `testWidgets` instead of `pumpWidget` directly. Follow up with
/// `pumpAndSettle` (or a single `pump` while testing the loading state).
Future<void> pumpEmployeeManagementApp(
  WidgetTester tester, {
  required EmployeeRepository employeeRepository,
}) async {
  // get_it's reset is asynchronous: it must complete before re-registering,
  // otherwise it wipes the new registrations when its future resolves.
  await getIt.reset();

  getIt
    ..registerLazySingleton<EmployeeRepository>(() => employeeRepository)
    ..registerFactory<EmployeeBloc>(
      () => EmployeeBloc(employeeRepository: getIt<EmployeeRepository>()),
    )
    ..registerFactory<EmployeeFilterCubit>(EmployeeFilterCubit.new)
    ..registerLazySingleton<ThemeCubit>(ThemeCubit.new);

  await tester.pumpWidget(const EmployeeManagementApp());
}

/// Fixes the test surface to [logicalSize] with a 1:1 pixel ratio.
///
/// Flutter test surfaces default to 800x600 logical pixels; layout tests
/// override them per case. Restores the original values automatically.
Future<void> setSurfaceSize(WidgetTester tester, Size logicalSize) async {
  tester.view.physicalSize = logicalSize;
  tester.view.devicePixelRatio = 1.0;

  addTearDown(tester.view.reset);
}

/// Sets the accessibility text scale for the current test and restores it
/// afterwards.
void setTextScale(WidgetTester tester, double factor) {
  tester.platformDispatcher.textScaleFactorTestValue = factor;

  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

/// Pumps the app, waits for it to settle, and asserts nothing overflowed or
/// threw - the shared body of every layout test.
Future<void> pumpAndAssertNoOverflow(
  WidgetTester tester, {
  required EmployeeRepository employeeRepository,
  double textScaleFactor = 1.0,
  Size surface = const Size(800, 600),
}) async {
  await setSurfaceSize(tester, surface);

  if (textScaleFactor != 1.0) {
    setTextScale(tester, textScaleFactor);
  }

  await pumpEmployeeManagementApp(tester, employeeRepository: employeeRepository);
  await tester.pumpAndSettle();

  expect(
    tester.takeException(),
    isNull,
    reason: 'Layout must not overflow at $surface (text scale $textScaleFactor).',
  );
}
