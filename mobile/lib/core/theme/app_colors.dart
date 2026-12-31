import 'package:flutter/material.dart';

/// Semantic colour tokens that the Material 3 scheme does not provide.
///
/// Defined as a [ThemeExtension] so every widget reads theme-aware values
/// through `Theme.of(context).extension<AppColors>()!` - no hard-coded colors
/// anywhere in widget code, and light/dark variants stay readable by design.
///
/// The highlight tokens are the GREEN of the 5-year rule (SPEC.md §5.1):
/// highlighted cards use `successContainer` as tint, `success` as border and
/// badge background, `onSuccess`/`onSuccessContainer` for text on them.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  /// Creates a palette; use [light] or [dark], never hand-rolled values.
  const AppColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  /// Highlight border and badge background.
  final Color success;

  /// Text/icons drawn on top of [success].
  final Color onSuccess;

  /// Highlighted card tint background.
  final Color successContainer;

  /// Text/icons drawn on top of [successContainer].
  final Color onSuccessContainer;

  /// Base colour of the loading shimmer skeleton.
  final Color shimmerBase;

  /// Moving highlight of the loading shimmer skeleton.
  final Color shimmerHighlight;

  /// Light-theme palette. Greens tuned for AA contrast on white surfaces.
  static const AppColors light = AppColors(
    success: Color(0xFF15803D),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFDCFCE7),
    onSuccessContainer: Color(0xFF14532D),
    shimmerBase: Color(0xFFE2E8F0),
    shimmerHighlight: Color(0xFFF1F5F9),
  );

  /// Dark-theme palette. Softer greens that stay readable on dark surfaces.
  static const AppColors dark = AppColors(
    success: Color(0xFF4ADE80),
    onSuccess: Color(0xFF052E16),
    successContainer: Color(0xFF1B3B26),
    onSuccessContainer: Color(0xFFBBF7D0),
    shimmerBase: Color(0xFF1E293B),
    shimmerHighlight: Color(0xFF334155),
  );

  @override
  AppColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? shimmerBase,
    Color? shimmerHighlight,
  }) {
    return AppColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other is! AppColors) {
      return this;
    }

    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer: Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight: Color.lerp(shimmerHighlight, other.shimmerHighlight, t)!,
    );
  }
}
