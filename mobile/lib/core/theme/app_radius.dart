/// Corner-radius tokens (SPEC.md §9).
///
/// A single radius scale keeps cards, sheets, chips and inputs visually
/// related; widgets must pick from these instead of inventing values.
library;

/// Named corner radii for boxes, cards and sheets.
class AppRadius {
  /// Small elements: chips, badges, inputs.
  static const double sm = 8;

  /// Cards and dialogs.
  static const double md = 12;

  /// Large surfaces: bottom sheets, highlighted card borders.
  static const double lg = 16;

  /// Fully rounded (pills, circular avatars use ShapeBuilder instead).
  static const double full = 999;

  /// Prevent instantiation; every member is static.
  AppRadius._();
}
