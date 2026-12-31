import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/core/responsive/breakpoints.dart';
import 'package:employee_management/features/employees/widgets/employee_grid_layout.dart';

void main() {
  group('EmployeeGridLayout.resolve', () {
    test('produces one column and a positive aspect ratio at 320px', () {
      final layout = EmployeeGridLayout.resolve(
        availableWidth: 320,
        windowWidth: 320,
        textScaler: TextScaler.noScaling,
      );

      expect(layout.columns, 1);
      expect(layout.childAspectRatio, greaterThan(0));
      expect(layout.horizontalPadding, EmployeeGridLayout.compactHorizontalPadding);
    });

    test('produces two columns at tablet width', () {
      final layout = EmployeeGridLayout.resolve(
        availableWidth: 834,
        windowWidth: 834,
        textScaler: TextScaler.noScaling,
      );

      expect(layout.columns, 2);
      expect(layout.horizontalPadding, EmployeeGridLayout.wideHorizontalPadding);
    });

    test('produces three columns at desktop width', () {
      final layout = EmployeeGridLayout.resolve(
        availableWidth: 1366,
        windowWidth: 1366,
        textScaler: TextScaler.noScaling,
      );

      expect(layout.columns, 3);
    });

    test('keeps four columns when the window is wide but the grid is capped', () {
      // Desktop windows centre the grid at maxContentWidth; the column count
      // must still follow the window class, not the capped grid width.
      final layout = EmployeeGridLayout.resolve(
        availableWidth: Breakpoints.maxContentWidth,
        windowWidth: 1920,
        textScaler: TextScaler.noScaling,
      );

      expect(layout.columns, 4);
      expect(layout.childAspectRatio, greaterThan(0));
    });

    test('grows the card height at 1.5x text scale', () {
      final atOneX = EmployeeGridLayout.resolve(
        availableWidth: 320,
        windowWidth: 320,
        textScaler: TextScaler.noScaling,
      );
      final atOnePointFiveX = EmployeeGridLayout.resolve(
        availableWidth: 320,
        windowWidth: 320,
        textScaler: TextScaler.linear(1.5),
      );

      // Same width, taller effective card -> smaller aspect ratio.
      expect(
        atOnePointFiveX.childAspectRatio,
        lessThan(atOneX.childAspectRatio),
      );
      // Exactly 1/1.5 of the 1x ratio for a linear scaler.
      expect(
        atOnePointFiveX.childAspectRatio,
        closeTo(atOneX.childAspectRatio / 1.5, 0.01),
      );
    });

    test('never produces a non-positive aspect ratio for degenerate widths', () {
      final layout = EmployeeGridLayout.resolve(
        availableWidth: 1,
        windowWidth: 1,
        textScaler: TextScaler.noScaling,
      );

      expect(layout.childAspectRatio, greaterThan(0));
    });
  });
}
