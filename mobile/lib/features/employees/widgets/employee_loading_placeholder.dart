import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/widget_keys.dart';

/// Shimmer placeholders shown while the first fetch runs (SPEC.md §7).
///
/// Mirrors the loaded layout (summary cards + employee cards) so the
/// transition from loading to content feels continuous. Colours come from
/// the [AppColors] shimmer tokens, which switch with the theme.
///
/// Called by the employee list screen in the loading state.
class EmployeeLoadingPlaceholder extends StatelessWidget {
  /// Creates the placeholder for the given grid column count.
  const EmployeeLoadingPlaceholder({super.key, required this.gridColumns});

  /// Columns the real grid will use; the skeleton matches it.
  final int gridColumns;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppColors>()!;

    // Skeleton fills use the shimmer base token (the Shimmer shader paints
    // over them); no widget invents its own colour.
    return Shimmer.fromColors(
      baseColor: appColors.shimmerBase,
      highlightColor: appColors.shimmerHighlight,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryRowPlaceholder(appColors),
            const SizedBox(height: AppSpacing.lg),
            GridView.count(
              key: loadingShimmerKey,
              crossAxisCount: gridColumns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 2.4,
              children: List.generate(
                gridColumns * 4,
                (index) => _buildCardPlaceholder(appColors),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Four summary-card skeletons in the same arrangement as the real ones.
  Widget _buildSummaryRowPlaceholder(AppColors appColors) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;
        final cardsPerRow = isCompact ? 2 : 4;
        final cardWidth =
            (constraints.maxWidth - AppSpacing.sm * (cardsPerRow - 1)) / cardsPerRow;

        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: List.generate(
            4,
            (index) => Container(
              width: cardWidth,
              height: 64,
              decoration: BoxDecoration(
                color: appColors.shimmerBase,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
        );
      },
    );
  }

  /// One employee-card skeleton with avatar, title and chip lines.
  Widget _buildCardPlaceholder(AppColors appColors) {
    return Container(
      padding: AppShadows.cardPadding,
      decoration: BoxDecoration(
        color: appColors.shimmerBase,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 24, backgroundColor: Colors.white),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLine(appColors, height: 14),
                    const SizedBox(height: AppSpacing.xs),
                    _buildLine(appColors, height: 10, widthFactor: 0.6),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _buildLine(appColors, height: 12, widthFactor: 0.8),
        ],
      ),
    );
  }

  /// One skeleton line of the given height and relative width.
  Container _buildLine(
    AppColors appColors, {
    required double height,
    double widthFactor = 1,
  }) {
    return Container(
      height: height,
      width: 120 * widthFactor,
      decoration: BoxDecoration(
        color: appColors.shimmerBase,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
    );
  }
}
