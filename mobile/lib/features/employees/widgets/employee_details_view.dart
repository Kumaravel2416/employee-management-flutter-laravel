import 'package:flutter/material.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/widget_keys.dart';
import '../models/employee_model.dart';

/// Employee details, shared by the compact bottom sheet and the wide dialog
/// (SPEC.md FR-9).
///
/// Shows every API field including email and employee code, and mirrors the
/// green highlight treatment of the card. Colours come from the [AppColors]
/// theme extension.
///
/// Called from `showEmployeeDetails` in this file.
class EmployeeDetailsContent extends StatelessWidget {
  /// Creates the details content for one employee.
  const EmployeeDetailsContent({super.key, required this.employee});

  /// The employee whose details are shown.
  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.extension<AppColors>()!;

    return SingleChildScrollView(
      key: employeeDetailsKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: employee.isHighlighted
                    ? appColors.success
                    : theme.colorScheme.primaryContainer,
                child: Text(
                  employee.initials,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: employee.isHighlighted
                        ? appColors.onSuccess
                        : theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      employee.name,
                      style: theme.textTheme.titleLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      employee.designation,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (employee.isHighlighted)
                Container(
                  key: employeeHighlightBadgeKey(employee.id),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: appColors.success,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    '5+ Years',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: appColors.onSuccess,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              _DetailChip(
                icon: Icons.business_outlined,
                label: employee.department,
                foreground: theme.colorScheme.onSurfaceVariant,
                background: theme.colorScheme.surfaceContainerHigh,
              ),
              _DetailChip(
                icon: employee.isActive
                    ? Icons.check_circle_outline
                    : Icons.pause_circle_outline,
                label: employee.isActive ? 'Active' : 'Inactive',
                foreground: theme.colorScheme.onSurfaceVariant,
                background: theme.colorScheme.surfaceContainerHigh,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _DetailRow(label: 'Employee code', value: employee.employeeCode),
          _DetailRow(label: 'Email', value: employee.email),
          _DetailRow(
            label: 'Joining date',
            value: employee.joiningDateFormatted,
          ),
          _DetailRow(
            label: 'Years of service',
            value: employee.yearsOfService == 0
                ? 'Under 1 year'
                : '${employee.yearsOfService} completed '
                    '${employee.yearsOfService == 1 ? 'year' : 'years'}',
          ),
        ],
      ),
    );
  }
}

/// One label/value fact row inside the details content.
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small chip used for department and status inside the details content.
class _DetailChip extends StatelessWidget {
  const _DetailChip({
    required this.icon,
    required this.label,
    required this.foreground,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}

/// Opens the employee details as a bottom sheet (compact) or dialog
/// (medium and wider) - SPEC.md FR-9 and `Breakpoints.shouldUseDialog`.
///
/// Called by the employee card's tap handler.
Future<void> showEmployeeDetails(BuildContext context, Employee employee) {
  final width = MediaQuery.sizeOf(context).width;

  if (Breakpoints.shouldUseDialog(width)) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Employee details'),
        content: EmployeeDetailsContent(employee: employee),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom:
            AppSpacing.lg +
            MediaQuery.viewInsetsOf(sheetContext).bottom +
            MediaQuery.paddingOf(sheetContext).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Employee details',
            style: Theme.of(sheetContext).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          Flexible(child: EmployeeDetailsContent(employee: employee)),
        ],
      ),
    ),
  );
}
