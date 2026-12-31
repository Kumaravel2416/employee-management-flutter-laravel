// Pure grid geometry for the employee list (SPEC.md §8).
//
// Centralises the columns/aspect-ratio math so the loaded grid, the loading
// skeleton and the layout tests all agree by construction. [resolve] is a
// pure function of available width and text scaler - unit tested in
// `test/features/employees/widgets/employee_grid_layout_test.dart`.
library;

import 'package:flutter/material.dart' show TextScaler;

import '../../../core/responsive/breakpoints.dart';

/// Geometry for one employee grid configuration.
class EmployeeGridLayout {
  /// Creates the geometry.
  const EmployeeGridLayout({
    required this.columns,
    required this.childAspectRatio,
    required this.horizontalPadding,
  });

  /// Number of card columns.
  final int columns;

  /// Card width divided by card height for [SliverGridDelegateWithFixedCrossAxisCount].
  final double childAspectRatio;

  /// Outer horizontal padding around the grid: tighter on phones.
  final double horizontalPadding;

  /// Card height at 1x text scale, chosen so every card element (including
  /// a wrapped chips row) fits with slack; the aspect ratio divides it by
  /// the actual card width.
  static const double baseCardHeight = 184;

  /// Outer horizontal padding around the grid: tighter on phones.
  static const double compactHorizontalPadding = 16;

  /// Outer horizontal padding on tablet/desktop widths.
  static const double wideHorizontalPadding = 24;

  /// Vertical gap between rows of cards.
  static const double mainAxisSpacing = 16;

  /// Horizontal gap between columns.
  static const double crossAxisSpacing = 16;

  /// Computes the grid geometry for a given width and text scaler.
  ///
  /// [windowWidth] decides the column class (SPEC.md §8) because the grid is
  /// centred and capped on desktop; [availableWidth] is the width the grid
  /// actually occupies and drives the card aspect ratio. [textScaler] grows
  /// the effective card height so large accessibility text never overflows.
  static EmployeeGridLayout resolve({
    required double availableWidth,
    required double windowWidth,
    required TextScaler textScaler,
  }) {
    final columns = Breakpoints.gridColumnsFor(windowWidth);
    final horizontalPadding = windowWidth < Breakpoints.mediumMin
        ? compactHorizontalPadding
        : wideHorizontalPadding;
    final cardWidth =
        (availableWidth - horizontalPadding * 2 - crossAxisSpacing * (columns - 1)) /
        columns;

    // Guard against degenerate widths in tests or split-screen edge cases:
    // the card must always keep a sane width for its column count.
    final effectiveCardWidth = cardWidth <= 0 ? availableWidth : cardWidth;

    // textScaler.scale() converts the design height to the height the text
    // actually needs at the current accessibility setting.
    final effectiveHeight = textScaler.scale(baseCardHeight);

    return EmployeeGridLayout(
      columns: columns,
      childAspectRatio: effectiveCardWidth / effectiveHeight,
      horizontalPadding: horizontalPadding,
    );
  }
}
