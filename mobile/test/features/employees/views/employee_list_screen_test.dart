import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:employee_management/core/errors/app_exception.dart';
import 'package:employee_management/core/theme/app_colors.dart';
import 'package:employee_management/core/utils/widget_keys.dart';
import 'package:employee_management/features/employees/models/employee_model.dart';
import 'package:employee_management/features/employees/widgets/employee_card.dart';

import '../../../helpers/mocks.dart';
import '../../../helpers/sample_employees.dart';
import '../../../helpers/widget_test_helpers.dart';

void main() {
  late MockEmployeeRepository repository;

  setUp(() {
    repository = MockEmployeeRepository();
  });

  /// Pumps the app with the sample list and waits for the first load.
  Future<void> pumpLoadedApp(
    WidgetTester tester, {
    Size surface = const Size(800, 1400),
  }) async {
    when(() => repository.fetchEmployees()).thenAnswer((_) async => sampleEmployees);
    await setSurfaceSize(tester, surface);
    await pumpEmployeeManagementApp(tester, employeeRepository: repository);
    await tester.pumpAndSettle();
  }

  testWidgets('shows shimmer placeholders while the first fetch runs', (tester) async {
    final completer = Completer<List<Employee>>();
    when(() => repository.fetchEmployees()).thenAnswer((_) => completer.future);

    await pumpEmployeeManagementApp(tester, employeeRepository: repository);
    await tester.pump();

    expect(find.byKey(loadingShimmerKey), findsOneWidget);
    expect(find.byType(EmployeeCard), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the summary cards and every employee once loaded', (tester) async {
    await pumpLoadedApp(tester);

    expect(find.byKey(employeeGridKey), findsOneWidget);
    expect(find.byType(EmployeeCard), findsNWidgets(5));

    // Summary counts computed client-side from the loaded list.
    expect(find.text('5'), findsOneWidget); // Total
    expect(find.text('4'), findsOneWidget); // Active
    expect(find.text('1'), findsOneWidget); // Inactive
    expect(find.text('2'), findsOneWidget); // 5+ Years

    for (final employee in sampleEmployees) {
      expect(find.text(employee.name), findsOneWidget);
    }
  });

  testWidgets('highlights long-serving active employees in green', (tester) async {
    await pumpLoadedApp(tester);

    // Highlighted: green tint plus badge.
    final highlighted = tester.widget<AnimatedContainer>(
      find.byKey(employeeCardKey(highlightedVeteran.id)),
    );
    expect(
      (highlighted.decoration as BoxDecoration).color,
      AppColors.light.successContainer,
    );
    expect(find.byKey(employeeHighlightBadgeKey(highlightedVeteran.id)), findsOneWidget);

    // Boundary: exactly five completed years is NOT highlighted.
    final boundary = tester.widget<AnimatedContainer>(
      find.byKey(employeeCardKey(exactlyFiveYears.id)),
    );
    expect(
      (boundary.decoration as BoxDecoration).color,
      isNot(AppColors.light.successContainer),
    );
    expect(find.byKey(employeeHighlightBadgeKey(exactlyFiveYears.id)), findsNothing);

    // An inactive veteran is never highlighted despite 8 years.
    expect(find.byKey(employeeHighlightBadgeKey(inactiveVeteran.id)), findsNothing);
  });

  testWidgets('shows the error view and recovers through Retry', (tester) async {
    // First call fails, the retry succeeds.
    var calls = 0;
    when(() => repository.fetchEmployees()).thenAnswer((_) async {
      calls += 1;

      if (calls == 1) {
        throw const NetworkException();
      }

      return sampleEmployees;
    });

    // Tall surface so every card is materialized in the lazy grid.
    await setSurfaceSize(tester, const Size(800, 1400));
    await pumpEmployeeManagementApp(tester, employeeRepository: repository);
    await tester.pumpAndSettle();

    expect(find.byKey(retryButtonKey), findsOneWidget);
    expect(find.text(const NetworkException().message), findsOneWidget);
    expect(find.byType(EmployeeCard), findsNothing);

    await tester.tap(find.byKey(retryButtonKey));
    await tester.pumpAndSettle();

    expect(find.byType(EmployeeCard), findsNWidgets(5));
    verify(() => repository.fetchEmployees()).called(2);
  });

  testWidgets('shows the empty state when the directory is empty and refreshes from it', (tester) async {
    // First call returns an empty directory, the refresh populates it.
    var calls = 0;
    when(() => repository.fetchEmployees()).thenAnswer((_) async {
      calls += 1;

      return calls == 1 ? const <Employee>[] : sampleEmployees;
    });

    // Tall surface so every card is materialized in the lazy grid.
    await setSurfaceSize(tester, const Size(800, 1400));
    await pumpEmployeeManagementApp(tester, employeeRepository: repository);
    await tester.pumpAndSettle();

    expect(find.byKey(emptyEmployeesKey), findsOneWidget);
    expect(find.text('No employees yet'), findsOneWidget);

    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();

    expect(find.byType(EmployeeCard), findsNWidgets(5));
    verify(() => repository.fetchEmployees()).called(2);
  });

  testWidgets('search narrows the list and offers Clear filters on no match', (tester) async {
    await pumpLoadedApp(tester);

    await tester.enterText(find.byKey(searchFieldKey), 'aarav');
    await tester.pumpAndSettle();

    expect(find.byType(EmployeeCard), findsNWidgets(1));
    expect(find.text('Aarav Sharma'), findsOneWidget);

    await tester.enterText(find.byKey(searchFieldKey), 'does-not-exist');
    await tester.pumpAndSettle();

    expect(find.byKey(emptySearchKey), findsOneWidget);
    expect(find.byKey(clearFiltersButtonKey), findsOneWidget);

    await tester.tap(find.byKey(clearFiltersButtonKey));
    await tester.pumpAndSettle();

    expect(find.byType(EmployeeCard), findsNWidgets(5));
    final field = tester.widget<TextField>(find.byKey(searchFieldKey));
    expect(field.controller?.text, isEmpty);
  });

  testWidgets('search also matches department and employee code', (tester) async {
    await pumpLoadedApp(tester);

    await tester.enterText(find.byKey(searchFieldKey), 'finance');
    await tester.pumpAndSettle();
    expect(find.byKey(employeeCardKey(exactlyFiveYears.id)), findsOneWidget);

    await tester.enterText(find.byKey(searchFieldKey), 'EMP-1005');
    await tester.pumpAndSettle();
    expect(find.byKey(employeeCardKey(leapDayJoiner.id)), findsOneWidget);
  });

  testWidgets('filter chips narrow the list by status', (tester) async {
    await pumpLoadedApp(tester);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Highlighted'));
    await tester.pumpAndSettle();
    expect(find.byType(EmployeeCard), findsNWidgets(2));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Inactive'));
    await tester.pumpAndSettle();
    expect(find.byType(EmployeeCard), findsNWidgets(1));
    expect(find.byKey(employeeCardKey(inactiveVeteran.id)), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Active'));
    await tester.pumpAndSettle();
    expect(find.byType(EmployeeCard), findsNWidgets(4));

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.byType(EmployeeCard), findsNWidgets(5));
  });

  testWidgets('sort menu reorders the list', (tester) async {
    // One column (400px) so vertical position directly reflects sort order.
    await pumpLoadedApp(tester, surface: const Size(400, 1600));

    // Default: Name (A-Z) - Aarav above Vikram.
    expect(
      tester.getTopLeft(find.byKey(employeeCardKey(highlightedVeteran.id))).dy,
      lessThan(tester.getTopLeft(find.byKey(employeeCardKey(leapDayJoiner.id))).dy),
    );

    await tester.tap(find.byIcon(Icons.sort_outlined));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Name (Z\u2013A)'));
    await tester.pumpAndSettle();

    // Reversed: Vikram above Aarav.
    expect(
      tester.getTopLeft(find.byKey(employeeCardKey(leapDayJoiner.id))).dy,
      lessThan(tester.getTopLeft(find.byKey(employeeCardKey(highlightedVeteran.id))).dy),
    );
  });

  testWidgets('pull-to-refresh keeps the content and fetches again', (tester) async {
    // Short surface so the grid genuinely scrolls: RefreshIndicator arms from
    // an overscroll drag at the top of a scrollable list.
    await pumpLoadedApp(tester, surface: const Size(800, 600));

    await tester.fling(find.byKey(employeeGridKey), const Offset(0, 300), 1000);
    await tester.pump();
    await tester.pumpAndSettle();

    // The list was never blanked during the refresh and no error appeared.
    expect(find.byType(EmployeeCard), findsWidgets);
    expect(find.byKey(employeeGridKey), findsOneWidget);
    verify(() => repository.fetchEmployees()).called(2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('theme toggle switches the app to dark mode', (tester) async {
    await pumpLoadedApp(tester, surface: const Size(800, 600));

    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);

    await tester.tap(find.byKey(themeToggleButtonKey));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });
}
