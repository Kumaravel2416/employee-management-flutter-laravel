import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/widget_keys.dart';
import '../models/employee_model.dart';

/// Employee card for the responsive grid (SPEC.md FR-2, §9).
///
/// Layout: initials avatar, name + designation, department + status chips,
/// joining date and completed years. Highlighted employees get a green tint
/// (theme `successContainer`), a green border (`success`) and a "5+ Years"
/// badge - all colours come from the [AppColors] theme extension, so both
/// themes stay readable and no colour is hard-coded here.
///
/// Called by the grid in `employee_list_screen.dart`; opens details on tap.
class EmployeeCard extends StatelessWidget {
  /// Creates the card for one employee.
  const EmployeeCard({super.key, required this.employee, required this.onTap});

  /// The employee to render.
  final Employee employee;

  /// Opens the details sheet/dialog (wired by the parent screen).
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.extension<AppColors>()!;
    final isHighlighted = employee.isHighlighted;

    return Semantics(
      button: true,
      label:
          '${employee.name}, ${employee.designation}, '
          '${employee.isActive ? 'active' : 'inactive'}, '
          '${employee.yearsOfService} years of service',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: AnimatedContainer(
            // AnimatedContainer animates the highlight tint/border when the
            // backend flag changes after a refresh (subtle 300 ms transition).
            duration: const Duration(milliseconds: 300),
            key: employeeCardKey(employee.id),
            padding: AppShadows.cardPadding,
            decoration: BoxDecoration(
              color: isHighlighted ? appColors.successContainer : theme.cardTheme.color,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: isHighlighted
                  ? Border.all(color: appColors.success, width: 1.5)
                  : Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
              boxShadow: AppShadows.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildAvatar(context, appColors),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            employee.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: isHighlighted
                                  ? appColors.onSuccessContainer
                                  : theme.colorScheme.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            employee.designation,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isHighlighted
                                  ? appColors.onSuccessContainer.withValues(alpha: 0.8)
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (isHighlighted) ...[
                      const SizedBox(width: AppSpacing.sm),
                      _buildHighlightBadge(context, appColors),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                // Wrap absorbs narrow screens and large text scales without
                // ever overflowing (verified by layout tests).
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _buildChip(
                      context: context,
                      label: employee.department,
                      icon: Icons.business_outlined,
                    ),
                    _buildStatusChip(context),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _buildFact(
                      context,
                      icon: Icons.calendar_today_outlined,
                      label: 'Joined ${employee.joiningDateFormatted}',
                      emphasized: isHighlighted,
                    ),
                    _buildFact(
                      context,
                      icon: Icons.schedule_outlined,
                      label:
                          employee.yearsOfService == 0
                              ? 'Under 1 year'
                              : '${employee.yearsOfService} '
                                '${employee.yearsOfService == 1 ? 'year' : 'years'}',
                      emphasized: isHighlighted,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Circle avatar with the employee initials.
  Widget _buildAvatar(BuildContext context, AppColors appColors) {
    final theme = Theme.of(context);

    return CircleAvatar(
      radius: 24,
      backgroundColor: employee.isHighlighted
          ? appColors.success
          : theme.colorScheme.primaryContainer,
      child: Text(
        employee.initials,
        style: theme.textTheme.titleSmall?.copyWith(
          color: employee.isHighlighted
              ? appColors.onSuccess
              : theme.colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// The green "5+ Years" badge shown only on highlighted cards.
  Widget _buildHighlightBadge(BuildContext context, AppColors appColors) {
    final theme = Theme.of(context);

    return Container(
      key: employeeHighlightBadgeKey(employee.id),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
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
    );
  }

  /// Small informational chip for department text.
  Widget _buildChip({
    required BuildContext context,
    required String label,
    required IconData icon,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// Active/Inactive status chip; colour derives from the M3 scheme so it
  /// adapts to both themes automatically.
  Widget _buildStatusChip(BuildContext context) {
    final theme = Theme.of(context);
    final isActive = employee.isActive;
    final backgroundColor = isActive
        ? theme.colorScheme.secondaryContainer
        : theme.colorScheme.surfaceContainerHighest;
    final foregroundColor = isActive
        ? theme.colorScheme.onSecondaryContainer
        : theme.colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: theme.textTheme.labelMedium?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// One-line fact (joining date / years of service) with a leading icon.
  Widget _buildFact(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool emphasized,
  }) {
    final theme = Theme.of(context);
    final appColors = theme.extension<AppColors>()!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: emphasized
              ? appColors.onSuccessContainer.withValues(alpha: 0.8)
              : theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: emphasized
                ? appColors.onSuccessContainer.withValues(alpha: 0.9)
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
