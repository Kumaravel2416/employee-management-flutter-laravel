// Soft shadow presets for elevated surfaces (SPEC.md §9).
//
// Elevation levels instead of one-off BoxShadows keep depth consistent
// between cards, sheets and dialogs in both themes.
library;

import 'package:flutter/material.dart';

import 'app_spacing.dart';

/// Named soft shadows.
class AppShadows {
  /// Cards resting on the background.
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x14273446),
      offset: Offset(0, 1),
      blurRadius: 3,
    ),
    BoxShadow(
      color: Color(0x1F273446),
      offset: Offset(0, 4),
      blurRadius: 8,
    ),
  ];

  /// Floating surfaces: dialogs and bottom sheets.
  static const List<BoxShadow> floating = [
    BoxShadow(
      color: Color(0x29273446),
      offset: Offset(0, 8),
      blurRadius: 24,
    ),
  ];

  /// Prevent instantiation; every member is static.
  AppShadows._();

  /// Standard card padding paired with [card] shadows, so call sites apply
  /// both with one import.
  static EdgeInsets get cardPadding => const EdgeInsets.all(AppSpacing.md);
}
