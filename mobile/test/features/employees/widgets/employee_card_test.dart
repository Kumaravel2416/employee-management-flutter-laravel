import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/core/theme/app_colors.dart';
import 'package:employee_management/core/theme/app_theme.dart';
import 'package:employee_management/core/utils/widget_keys.dart';
import 'package:employee_management/features/employees/models/employee_model.dart';
import 'package:employee_management/features/employees/widgets/employee_card.dart';

import '../../../helpers/sample_employees.dart';

void main() {
  /// Pumps one card in the light theme at a phone-like width.
  Future<void> pumpCard(
    WidgetTester tester,
    Employee employee, {
    VoidCallback? onTap,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildLightTheme(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 320,
              child: EmployeeCard(employee: employee, onTap: onTap ?? () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Reads the card container's box decoration.
  BoxDecoration decorationOf(WidgetTester tester, int employeeId) {
    final container = tester.widget<AnimatedContainer>(
      find.byKey(employeeCardKey(employeeId)),
    );

    return container.decoration as BoxDecoration;
  }

  testWidgets('highlighted employee gets the green tint, border and badge', (tester) async {
    await pumpCard(tester, highlightedVeteran);

    final decoration = decorationOf(tester, highlightedVeteran.id);

    expect(decoration.color, AppColors.light.successContainer);
    expect((decoration.border as Border).top.color, AppColors.light.success);
    expect(find.byKey(employeeHighlightBadgeKey(highlightedVeteran.id)), findsOneWidget);
    expect(find.text('5+ Years'), findsOneWidget);
  });

  testWidgets('exactly five completed years is NOT highlighted', (tester) async {
    await pumpCard(tester, exactlyFiveYears);

    final decoration = decorationOf(tester, exactlyFiveYears.id);

    expect(decoration.color, isNot(AppColors.light.successContainer));
    expect((decoration.border as Border).top.color, isNot(AppColors.light.success));
    expect(find.byKey(employeeHighlightBadgeKey(exactlyFiveYears.id)), findsNothing);
  });

  testWidgets('an inactive long-tenured employee is never highlighted', (tester) async {
    await pumpCard(tester, inactiveVeteran);

    final decoration = decorationOf(tester, inactiveVeteran.id);

    expect(decoration.color, isNot(AppColors.light.successContainer));
    expect(find.byKey(employeeHighlightBadgeKey(inactiveVeteran.id)), findsNothing);
    expect(find.text('Inactive'), findsOneWidget);
  });

  testWidgets('shows the joining date and completed years', (tester) async {
    await pumpCard(tester, highlightedVeteran);

    expect(find.text('Joined 15 Jun 2016'), findsOneWidget);
    expect(find.text('10 years'), findsOneWidget);
  });

  testWidgets('uses a singular year label for a one-year employee', (tester) async {
    await pumpCard(tester, recentJoiner);

    expect(find.text('1 year'), findsOneWidget);
  });

  testWidgets('tapping the card invokes the tap callback', (tester) async {
    var taps = 0;

    await pumpCard(tester, highlightedVeteran, onTap: () => taps++);

    await tester.tap(find.byKey(employeeCardKey(highlightedVeteran.id)));
    await tester.pumpAndSettle();

    expect(taps, 1);
  });
}
