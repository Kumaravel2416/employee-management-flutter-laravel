import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/widget_keys.dart';

/// Search field for the employee list (SPEC.md FR-4).
///
/// Fully client-side: every keystroke notifies the filter cubit, which
/// re-applies the (cheap, in-memory) filters. Shows a clear button whenever
/// a query is present. Input: none. Output: query changes through [onChanged].
///
/// Called by the employee list screen.
class EmployeeSearchBar extends StatelessWidget {
  /// Creates the search bar with its current query and change callback.
  const EmployeeSearchBar({
    super.key,
    required this.query,
    required this.onChanged,
    required this.controller,
  });

  /// Current query (kept in sync so the clear button appears/disappears).
  final String query;

  /// Notifies the filter cubit on every keystroke.
  final ValueChanged<String> onChanged;

  /// Owns the editable text (created by the screen).
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: searchFieldKey,
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      keyboardType: TextInputType.text,
      decoration: InputDecoration(
        hintText: 'Search by name, role, department or code',
        prefixIcon: const Icon(Icons.search_outlined),
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear_outlined),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
                tooltip: 'Clear search',
              ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 4,
        ),
      ),
    );
  }
}
