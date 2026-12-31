// Shared mocktail doubles for the mobile test suite.
//
// One definition per seam keeps the mock names identical across unit, bloc
// and widget tests, and makes it obvious which layer each test fakes:
// API-service tests fake [MockDio], repository tests fake
// [MockEmployeeApiService], bloc and widget tests fake
// [MockEmployeeRepository].
library;

import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';

import 'package:employee_management/features/employees/repositories/employee_repository.dart';
import 'package:employee_management/features/employees/services/employee_api_service.dart';

/// Mocked Dio so API-service tests never perform real networking.
class MockDio extends Mock implements Dio {}

/// Mocked API service for repository tests.
class MockEmployeeApiService extends Mock implements EmployeeApiService {}

/// Mocked repository for bloc and widget tests.
class MockEmployeeRepository extends Mock implements EmployeeRepository {}
