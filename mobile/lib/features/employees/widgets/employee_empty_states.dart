// The two list-empty situations, told apart by context (SPEC.md §7, E-6, E-8).
//
// The API returning zero employees and the user's filters matching nothing
// look similar but need different guidance, so each gets its own copy and
// key. Both wrap the shared [AppEmptyState] layout.
library;

import 'package:flutter/material.dart';

import '../../../core/utils/widget_keys.dart';
import '../../../core/widgets/app_empty_state.dart';

/// Shown when the API successfully returned an empty directory.
///
/// [onRetry] lets the user re-check (e.g. right after seeding the backend).
Widget buildEmptyEmployeesState({required VoidCallback onRetry}) {
  return AppEmptyState(
    key: emptyEmployeesKey,
    icon: Icons.group_off_outlined,
    title: 'No employees yet',
    message: 'The directory is empty on the server. '
        'Seed the backend database and try again.',
    actionIcon: Icons.refresh,
    actionLabel: 'Refresh',
    onAction: onRetry,
  );
}

/// Shown when search text or filters matched none of the loaded employees.
///
/// [onClearFilters] resets the filter cubit so the full list returns.
Widget buildEmptySearchState({required VoidCallback onClearFilters}) {
  return AppEmptyState(
    key: emptySearchKey,
    icon: Icons.person_search_outlined,
    title: 'No matching employees',
    message: 'No employee matches the current search or filters. '
        'Try a different term or clear the filters.',
    actionKey: clearFiltersButtonKey,
    actionLabel: 'Clear filters',
    onAction: onClearFilters,
  );
}
