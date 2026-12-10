import 'package:flutter/material.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/lead_status.dart';

class StatusFilterBar extends StatelessWidget {
  const StatusFilterBar({
    super.key,
    required this.selectedStatus,
    required this.onSelected,
  });

  final LeadStatus? selectedStatus;
  final ValueChanged<LeadStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    final items = <LeadStatus?>[null, ...LeadStatus.values];
    final statusColors = context.statusColors;

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final status = items[index];
          final isSelected = selectedStatus == status;
          final token =
              status != null ? statusColors.forStatus(status) : null;
          return _FilterChipItem(
            label: status?.label ?? 'All',
            token: token,
            selected: isSelected,
            onTap: () => onSelected(status),
          );
        },
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.token,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final StatusColorPair? token;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final selectedBg = token?.background ?? scheme.primaryContainer;
    final selectedFg = token?.foreground ?? scheme.onPrimaryContainer;
    final selectedBorder = token?.border ?? scheme.primary;

    return FilterChip(
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      backgroundColor: scheme.surfaceContainerLowest,
      selectedColor: selectedBg,
      side: BorderSide(
        color: selected ? selectedBorder : scheme.outlineVariant,
        width: 1,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (token != null) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: token!.foreground,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? selectedFg : scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
