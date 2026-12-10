import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';

class LeadActionBar extends StatelessWidget {
  const LeadActionBar({
    super.key,
    required this.onCall,
    required this.onEmail,
    required this.onUpdateStatus,
    required this.onEdit,
    this.isUpdatingStatus = false,
  });

  final VoidCallback onCall;
  final VoidCallback onEmail;
  final VoidCallback onUpdateStatus;
  final VoidCallback onEdit;
  final bool isUpdatingStatus;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionTile(
            icon: Icons.call_outlined,
            label: 'Call',
            onTap: onCall,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _ActionTile(
            icon: Icons.email_outlined,
            label: 'Email',
            onTap: onEmail,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _ActionTile(
            icon: Icons.swap_horiz_rounded,
            label: 'Status',
            isLoading: isUpdatingStatus,
            onTap: onUpdateStatus,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _ActionTile(
            icon: Icons.edit_outlined,
            label: 'Edit',
            onTap: onEdit,
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isLoading = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isLoading ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm + 4,
            horizontal: AppSpacing.xs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: isLoading
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: scheme.primary,
                        ),
                      )
                    : Icon(
                        icon,
                        size: 18,
                        color: scheme.primary,
                      ),
              ),
              const SizedBox(height: AppSpacing.xs + 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
