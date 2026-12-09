import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/stat_card.dart';
import '../../auth/presentation/auth_controller.dart';
import 'dashboard_controller.dart';
import 'widgets/recent_activity_tile.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // select: rebuild the greeting only when the name changes
    final name = ref.watch(
      authControllerProvider.select((s) => s.valueOrNull?.user?.name ?? ''),
    );
    final dashboard = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(dashboardProvider.future),
        child: dashboard.when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(
            message: 'Could not load dashboard.',
            onRetry: () => ref.invalidate(dashboardProvider),
          ),
          data: (data) => ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text('Hello, $name 👋',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSpacing.xs),
              Text("Here's your lead overview",
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.outline)),
              const SizedBox(height: AppSpacing.md),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: AppSpacing.sm + 4,
                crossAxisSpacing: AppSpacing.sm + 4,
                childAspectRatio: 1.4,
                children: [
                  StatCard(
                    title: 'Total Leads',
                    value: data.stats.total,
                    icon: Icons.groups_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  StatCard(
                    title: 'New Leads',
                    value: data.stats.newLeads,
                    icon: Icons.fiber_new_outlined,
                    color: AppColors.statusNew,
                  ),
                  StatCard(
                    title: 'Interested',
                    value: data.stats.interested,
                    icon: Icons.thumb_up_alt_outlined,
                    color: AppColors.statusInterested,
                  ),
                  StatCard(
                    title: 'Converted',
                    value: data.stats.converted,
                    icon: Icons.check_circle_outline,
                    color: AppColors.statusConverted,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Activities',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  TextButton(
                    onPressed: () => context.go(Routes.leads),
                    child: const Text('View leads'),
                  ),
                ],
              ),
              for (final a in data.activities) RecentActivityTile(activity: a),
            ],
          ),
        ),
      ),
    );
  }
}