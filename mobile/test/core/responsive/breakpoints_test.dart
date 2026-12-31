import 'package:flutter_test/flutter_test.dart';

import 'package:employee_management/core/responsive/breakpoints.dart';

void main() {
  group('Breakpoints.sizeFor', () {
    test('classifies phone widths as compact', () {
      expect(Breakpoints.sizeFor(320), WindowSize.compact);
      expect(Breakpoints.sizeFor(599), WindowSize.compact);
    });

    test('classifies tablet widths as medium', () {
      expect(Breakpoints.sizeFor(600), WindowSize.medium);
      expect(Breakpoints.sizeFor(834), WindowSize.medium);
      expect(Breakpoints.sizeFor(1023), WindowSize.medium);
    });

    test('classifies desktop widths as expanded', () {
      expect(Breakpoints.sizeFor(1024), WindowSize.expanded);
      expect(Breakpoints.sizeFor(1920), WindowSize.expanded);
    });
  });

  group('Breakpoints.gridColumnsFor', () {
    test('uses one column below 600px', () {
      expect(Breakpoints.gridColumnsFor(320), 1);
      expect(Breakpoints.gridColumnsFor(599.9), 1);
    });

    test('uses two columns between 600 and 1024px', () {
      expect(Breakpoints.gridColumnsFor(600), 2);
      expect(Breakpoints.gridColumnsFor(834), 2);
      expect(Breakpoints.gridColumnsFor(1023.9), 2);
    });

    test('uses three columns above 1024px', () {
      expect(Breakpoints.gridColumnsFor(1024), 3);
      expect(Breakpoints.gridColumnsFor(1439), 3);
    });

    test('uses four columns above 1440px', () {
      expect(Breakpoints.gridColumnsFor(1440), 4);
      expect(Breakpoints.gridColumnsFor(1920), 4);
    });
  });

  group('Breakpoints detail-surface and content-cap decisions', () {
    test('uses a bottom sheet only below 600px', () {
      expect(Breakpoints.shouldUseDialog(599), isFalse);
      expect(Breakpoints.shouldUseDialog(600), isTrue);
      expect(Breakpoints.shouldUseDialog(1366), isTrue);
    });

    test('caps content width only on expanded widths', () {
      expect(Breakpoints.shouldCapContentWidth(1023), isFalse);
      expect(Breakpoints.shouldCapContentWidth(1024), isTrue);
      expect(Breakpoints.shouldCapContentWidth(2560), isTrue);
    });
  });
}
