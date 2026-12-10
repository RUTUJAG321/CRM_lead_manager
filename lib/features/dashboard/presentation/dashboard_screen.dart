import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/stat_card.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../leads/domain/lead_status.dart';
import '../../leads/presentation/leads_controller.dart';
import 'dashboard_controller.dart';
import 'widgets/recent_activity_tile.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _openLeadsWithFilter(
    BuildContext context,
    WidgetRef ref,
    LeadStatus? status,
  ) {
    ref.read(leadsControllerProvider.notifier).filterByStatus(status);
    context.go(Routes.leads);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final statusColors = context.statusColors;

    final name = ref.watch(
      authControllerProvider.select((s) => s.valueOrNull?.user?.name ?? ''),
    );
    final dashboard = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'View Leads',
            icon: const Icon(Icons.people_outline_rounded),
            onPressed: () => context.go(Routes.leads),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: IconButton(
              tooltip: 'Profile & Settings',
              onPressed: () => context.go(Routes.profile),
              icon: CircleAvatar(
                radius: 15,
                backgroundColor: scheme.primaryContainer,
                child: Text(
                  _initials(name),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(dashboardProvider.future),
        child: dashboard.when(
          loading: () => const LoadingView(),
          error: (e, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: 420,
                child: ErrorView(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(dashboardProvider),
                ),
              ),
            ],
          ),
          data: (data) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(
                'Hello, ${name.isEmpty ? 'there' : name}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                "Here's your pipeline overview",
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: AppSpacing.sm + 4,
                crossAxisSpacing: AppSpacing.sm + 4,
                childAspectRatio: 1.32,
                children: [
                  StatCard(
                    title: 'Total Leads',
                    value: data.stats.total,
                    icon: Icons.groups_outlined,
                    color: scheme.onPrimaryContainer,
                    backgroundColor: scheme.primaryContainer,
                    onTap: () => _openLeadsWithFilter(context, ref, null),
                  ),
                  StatCard(
                    title: 'New Leads',
                    value: data.stats.newLeads,
                    icon: Icons.fiber_new_outlined,
                    color: statusColors.newLead.foreground,
                    backgroundColor: statusColors.newLead.background,
                    onTap: () =>
                        _openLeadsWithFilter(context, ref, LeadStatus.newLead),
                  ),
                  StatCard(
                    title: 'Interested Leads',
                    value: data.stats.interested,
                    icon: Icons.thumb_up_alt_outlined,
                    color: statusColors.interested.foreground,
                    backgroundColor: statusColors.interested.background,
                    onTap: () => _openLeadsWithFilter(
                      context,
                      ref,
                      LeadStatus.interested,
                    ),
                  ),
                  StatCard(
                    title: 'Converted Leads',
                    value: data.stats.converted,
                    icon: Icons.check_circle_outline_rounded,
                    color: statusColors.converted.foreground,
                    backgroundColor: statusColors.converted.background,
                    onTap: () => _openLeadsWithFilter(
                      context,
                      ref,
                      LeadStatus.converted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Activities',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => context.go(Routes.leads),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: const Text('All Leads'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (data.activities.isEmpty)
                const Card(
                  child: EmptyView(
                    title: 'No recent activities',
                    message:
                        'Lead calls, emails, and status changes appear here.',
                    icon: Icons.history_rounded,
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < data.activities.length; i++) ...[
                        RecentActivityTile(activity: data.activities[i]),
                        if (i < data.activities.length - 1) const Divider(),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
