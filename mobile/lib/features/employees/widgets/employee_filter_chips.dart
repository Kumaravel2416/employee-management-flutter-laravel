import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../models/employee_filter.dart';

/// Status filter chips: All, Highlighted, Active, Inactive (SPEC.md FR-5).
///
/// A Wrap of Material 3 choice chips bound to the filter cubit. Input: the
/// selected [EmployeeFilter]; output: new selections through [onSelected].
///
/// Called by the employee list screen.
class EmployeeFilterChips extends StatelessWidget {
  /// Creates the chips with the current selection.
  const EmployeeFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  /// Filter currently applied.
  final EmployeeFilter selected;

  /// Notifies the filter cubit when the user picks a chip.
  final ValueChanged<EmployeeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      children: [
        for (final filter in EmployeeFilter.values)
          ChoiceChip(
            label: Text(filter.label),
            selected: selected == filter,
            onSelected: (isSelected) {
              if (isSelected) {
                onSelected(filter);
              }
            },
          ),
      ],
    );
  }
}
