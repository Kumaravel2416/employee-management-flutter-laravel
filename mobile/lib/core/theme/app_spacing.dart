/// Spacing tokens on the 8-point grid (SPEC.md §9).
///
/// Widgets use these named steps instead of raw doubles, which keeps the
/// rhythm consistent and makes margins easy to reason about in review.
library;

/// Named spacing values on the 8px grid (4px allowed as the half step).
class AppSpacing {
  /// Half step - dense interiors such as chip padding.
  static const double xs = 4;

  /// One grid step - related elements inside a card.
  static const double sm = 8;

  /// Two grid steps - default padding inside cards and sheets.
  static const double md = 16;

  /// Three grid steps - separation between cards and sections.
  static const double lg = 24;

  /// Four grid steps - page-level breathing room.
  static const double xl = 32;

  /// Prevent instantiation; every member is static.
  AppSpacing._();
}
