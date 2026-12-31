import 'package:flutter/material.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../models/employee_summary.dart';

/// The four summary cards: Total, Active, Inactive, 5+ Years (SPEC.md FR-3).
///
/// Counts come from [EmployeeSummary] computed on the loaded list. Layout is
/// responsive: two cards per row below 600 px, one row of four above - a
/// Wrap with computed widths keeps every label readable at 320 px and at
/// 1.5x text scale without overflow.
///
/// Called by the employee list screen whenever data is loaded.
class EmployeeSummarySection extends StatelessWidget {
  /// Creates the summary from the given counts.
  const EmployeeSummarySection({super.key, required this.summary});

  /// Aggregates rendered by the cards.
  final EmployeeSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // LayoutBuilder gives the width actually available here, which stays
    // correct inside the centred max-width container on desktop widths.
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final isCompact = availableWidth < 600;
        // Two cards per row below 600px, one row of four above; the Wrap
        // absorbs any rounding remainder.
        final cardsPerRow = isCompact ? 2 : 4;
        final cardWidth =
            (availableWidth - AppSpacing.sm * (cardsPerRow - 1)) / cardsPerRow;

        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _SummaryCard(
              label: 'Total',
              value: summary.total,
              icon: Icons.groups_outlined,
              color: theme.colorScheme.primary,
              width: cardWidth,
            ),
            _SummaryCard(
              label: 'Active',
              value: summary.activeCount,
              icon: Icons.check_circle_outline,
              color: theme.colorScheme.primary,
              width: cardWidth,
            ),
            _SummaryCard(
              label: 'Inactive',
              value: summary.inactiveCount,
              icon: Icons.pause_circle_outline,
              color: theme.colorScheme.onSurfaceVariant,
              width: cardWidth,
            ),
            _SummaryCard(
              label: '5+ Years',
              value: summary.highlightedCount,
              icon: Icons.workspace_premium_outlined,
              color: theme.colorScheme.primary,
              width: cardWidth,
            ),
          ],
        );
      },
    );
  }
}

/// One summary card: icon, count and label on a tinted surface.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.width,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: width,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // FittedBox scales the number down instead of overflowing
                // on tiny cards at large text scales.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$value',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
