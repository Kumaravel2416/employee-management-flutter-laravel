// Stable [Key]s for widgets that tests and accessibility tools target.
//
// Centralising them prevents typos between the widget and its test, and
// documents exactly which widgets are part of the app's observable surface.
// Used across `features/employees/widgets` and every widget test.
library;

import 'package:flutter/foundation.dart';

/// The responsive employee grid.
const Key employeeGridKey = Key('employee-grid');

/// Key builder for an employee card, unique per employee id.
Key employeeCardKey(int employeeId) => ValueKey('employee-card-$employeeId');

/// Key builder for the "5+ Years" badge on highlighted cards.
Key employeeHighlightBadgeKey(int employeeId) => ValueKey('employee-highlight-badge-$employeeId');

/// The retry button on the error view.
const Key retryButtonKey = Key('retry-button');

/// The empty state shown when the API returns zero employees.
const Key emptyEmployeesKey = Key('empty-employees-state');

/// The empty state shown when search or filters match nothing.
const Key emptySearchKey = Key('empty-search-state');

/// The "Clear filters" action inside [emptySearchKey].
const Key clearFiltersButtonKey = Key('clear-filters-button');

/// The shimmer placeholder grid shown while loading.
const Key loadingShimmerKey = Key('loading-shimmer');

/// The search text field.
const Key searchFieldKey = Key('search-field');

/// The light/dark toggle in the app bar.
const Key themeToggleButtonKey = Key('theme-toggle-button');

/// The employee details content (inside the sheet or the dialog).
const Key employeeDetailsKey = Key('employee-details');
