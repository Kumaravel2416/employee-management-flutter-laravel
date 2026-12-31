import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:employee_management/core/responsive/breakpoints.dart';
import 'package:employee_management/core/utils/widget_keys.dart';
import 'package:employee_management/features/employees/widgets/employee_card.dart';

import '../../../helpers/mocks.dart';
import '../../../helpers/sample_employees.dart';
import '../../../helpers/widget_test_helpers.dart';

/// Layout and adaptive-surface coverage (SPEC.md §8, §13.6):
/// grid columns per width class, the centred content cap, bottom sheet vs
/// dialog details, and no overflow at 320px or with 1.5x accessibility text.
void main() {
  late MockEmployeeRepository repository;

  setUp(() {
    repository = MockEmployeeRepository();
    when(() => repository.fetchEmployees()).thenAnswer((_) async => sampleEmployees);
  });

  /// Pumps the loaded app at a fixed surface size.
  Future<void> pumpAt(WidgetTester tester, Size surface) async {
    await pumpAndAssertNoOverflow(
      tester,
      employeeRepository: repository,
      surface: surface,
    );
  }

  group('responsive grid', () {
    testWidgets('renders one column at 320px without overflow', (tester) async {
      await pumpAt(tester, const Size(320, 668));

      expect(gridColumns(tester), 1);
    });

    testWidgets('renders two columns at tablet width without overflow', (tester) async {
      await pumpAt(tester, const Size(834, 1112));

      expect(gridColumns(tester), 2);
    });

    testWidgets('renders three columns at desktop width without overflow', (tester) async {
      await pumpAt(tester, const Size(1366, 900));

      expect(gridColumns(tester), 3);
    });

    testWidgets('renders four columns and centres the capped content on wide windows', (tester) async {
      await pumpAt(tester, const Size(1920, 1080));

      expect(gridColumns(tester), 4);

      final gridRect = tester.getRect(find.byKey(employeeGridKey));
      expect(gridRect.width, closeTo(Breakpoints.maxContentWidth, 0.5));
      // Centred: equal margins on both sides.
      expect(gridRect.left, closeTo((1920 - Breakpoints.maxContentWidth) / 2, 0.5));
    });
  });

  group('detail surface adapts to width (SPEC.md FR-9)', () {
    testWidgets('opens employee details in a dialog at 600px and wider', (tester) async {
      await pumpAt(tester, const Size(800, 600));

      await tester.tap(find.byKey(employeeCardKey(highlightedVeteran.id)));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byKey(employeeDetailsKey), findsOneWidget);
      expect(find.text('aarav.sharma@nimbusforge.in'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byKey(employeeHighlightBadgeKey(highlightedVeteran.id)),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('opens employee details in a bottom sheet below 600px', (tester) async {
      await pumpAt(tester, const Size(400, 800));

      await tester.tap(find.byKey(employeeCardKey(highlightedVeteran.id)));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byKey(employeeDetailsKey), findsOneWidget);
      expect(find.text('aarav.sharma@nimbusforge.in'), findsOneWidget);

      // Tap the scrim above the sheet to dismiss it.
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
    });
  });

  group('large accessibility text', () {
    testWidgets('does not overflow at 320px with 1.5x text scale', (tester) async {
      await pumpAndAssertNoOverflow(
        tester,
        employeeRepository: repository,
        surface: const Size(320, 668),
        textScaleFactor: 1.5,
      );

      expect(find.byType(EmployeeCard), findsWidgets);
    });

    testWidgets('does not overflow at tablet width with 1.5x text scale', (tester) async {
      await pumpAndAssertNoOverflow(
        tester,
        employeeRepository: repository,
        surface: const Size(834, 1112),
        textScaleFactor: 1.5,
      );

      expect(gridColumns(tester), 2);
    });
  });
}

/// Reads the cross-axis column count of the employee grid.
int gridColumns(WidgetTester tester) {
  final grid = tester.widget<GridView>(find.byKey(employeeGridKey));
  final delegate = grid.gridDelegate;

  return (delegate as SliverGridDelegateWithFixedCrossAxisCount).crossAxisCount;
}
