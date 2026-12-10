import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/lead_status.dart';

Future<LeadStatus?> showStatusBottomSheet(
  BuildContext context, {
  required LeadStatus currentStatus,
}) {
  return showModalBottomSheet<LeadStatus>(
    context: context,
    showDragHandle: true,
    builder: (context) => _StatusBottomSheet(currentStatus: currentStatus),
  );
}

class _StatusBottomSheet extends StatelessWidget {
  const _StatusBottomSheet({required this.currentStatus});

  final LeadStatus currentStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final statusColors = context.statusColors;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Update Lead Status',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Select the current pipeline stage for this lead',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final status in LeadStatus.values) ...[
              Builder(
                builder: (context) {
                  final token = statusColors.forStatus(status);
                  final isCurrent = status == currentStatus;
                  return InkWell(
                    borderRadius: BorderRadius.circular(AppSpacing.radius),
                    onTap: () => Navigator.of(context).pop(status),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm + 4,
                      ),
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? token.background
                            : scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(AppSpacing.radius),
                        border: Border.all(
                          color: isCurrent
                              ? token.border
                              : scheme.outlineVariant,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: token.foreground,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm + 4),
                          Expanded(
                            child: Text(
                              status.label,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: isCurrent
                                    ? token.foreground
                                    : scheme.onSurface,
                                fontWeight: isCurrent
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          if (isCurrent)
                            Icon(
                              Icons.check_circle_rounded,
                              color: token.foreground,
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              if (status != LeadStatus.values.last)
                const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}
