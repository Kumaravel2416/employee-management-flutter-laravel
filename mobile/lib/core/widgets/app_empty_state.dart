import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Generic empty state used by the employee screen (SPEC.md §7).
///
/// Input: an icon, a title, a supporting message and an optional action.
/// The employee feature specialises copy for "no employees yet" and
/// "no search matches" (see `widgets/employee_empty_states.dart`).
class AppEmptyState extends StatelessWidget {
  /// Creates an empty state with an optional action button.
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.actionIcon = Icons.filter_alt_off_outlined,
    this.actionKey,
  });

  /// Large icon conveying the reason (e.g. `Icons.group_off_outlined`).
  final IconData icon;

  /// Short headline, one line.
  final String title;

  /// Supporting sentence explaining what the user can do.
  final String message;

  /// Label for the optional action; hidden when null.
  final String? actionLabel;

  /// Callback for the optional action; hidden when null.
  final VoidCallback? onAction;

  /// Icon shown on the optional action button.
  final IconData actionIcon;

  /// Stable key for the optional action button (tests and tools).
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FilledButton.tonalIcon(
                key: actionKey,
                onPressed: onAction,
                icon: Icon(actionIcon),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
