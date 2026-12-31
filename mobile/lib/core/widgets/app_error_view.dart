import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../utils/widget_keys.dart';

/// Generic error view with a Retry action (SPEC.md §7, FR-8).
///
/// Shown by the employee screen whenever the bloc reaches `EmployeeError`.
/// Input: the user-facing message and the retry callback. Output: a centred
/// illustration-style layout with a [retryButtonKey] button so widget tests
/// can verify the retry flow end to end.
class AppErrorView extends StatelessWidget {
  /// Creates the error view.
  const AppErrorView({super.key, required this.message, required this.onRetry});

  /// Human-readable failure explanation (from an [AppException]).
  final String message;

  /// Invoked when the user taps Retry; re-triggers the load.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 56, color: theme.colorScheme.error),
            const SizedBox(height: AppSpacing.lg),
            Text('Something went wrong', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              key: retryButtonKey,
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
