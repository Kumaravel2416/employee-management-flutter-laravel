import 'package:flutter/material.dart';

import '../models/employee_sort_option.dart';

/// Sort menu for the employee list (SPEC.md FR-6).
///
/// A popup menu listing every [EmployeeSortOption] with a checkmark on the
/// active one. Input: the selected option; output: new selections through
/// [onSelected]. Called by the employee list screen.
class EmployeeSortMenu extends StatelessWidget {
  /// Creates the menu with the current selection.
  const EmployeeSortMenu({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  /// Sort currently applied.
  final EmployeeSortOption selected;

  /// Notifies the filter cubit when the user picks an option.
  final ValueChanged<EmployeeSortOption> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<EmployeeSortOption>(
      tooltip: 'Sort employees',
      icon: const Icon(Icons.sort_outlined),
      initialValue: selected,
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final option in EmployeeSortOption.values)
          PopupMenuItem(
            value: option,
            child: Row(
              children: [
                if (option == selected)
                  const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(Icons.check, size: 18),
                  ),
                Text(option.label),
              ],
            ),
          ),
      ],
    );
  }
}
