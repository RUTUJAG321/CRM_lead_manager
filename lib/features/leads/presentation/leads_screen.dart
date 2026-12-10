import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/route_names.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import 'leads_controller.dart';
import 'widgets/lead_card.dart';
import 'widgets/lead_search_bar.dart';
import 'widgets/status_filter_bar.dart';

class LeadsScreen extends ConsumerStatefulWidget {
  const LeadsScreen({super.key});

  @override
  ConsumerState<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends ConsumerState<LeadsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      ref.read(leadsControllerProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final query = ref.watch(
      leadsControllerProvider.select((s) => s.valueOrNull?.query ?? ''),
    );
    final selectedStatus = ref.watch(
      leadsControllerProvider.select((s) => s.valueOrNull?.selectedStatus),
    );
    final totalCount = ref.watch(
      leadsControllerProvider.select((s) => s.valueOrNull?.totalCount),
    );
    final leadsAsync = ref.watch(leadsControllerProvider);
    final hasFilters = query.isNotEmpty || selectedStatus != null;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Leads'),
            if (totalCount != null) ...[
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Text(
                  '$totalCount',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (hasFilters)
            TextButton.icon(
              onPressed: () =>
                  ref.read(leadsControllerProvider.notifier).resetFilters(),
              icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
              label: const Text('Reset'),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: scheme.surface,
            padding: const EdgeInsets.only(
              top: AppSpacing.sm + 4,
              bottom: AppSpacing.sm + 4,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: LeadSearchBar(
                    initialQuery: query,
                    onSearchChanged: (q) =>
                        ref.read(leadsControllerProvider.notifier).search(q),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm + 4),
                StatusFilterBar(
                  selectedStatus: selectedStatus,
                  onSelected: (status) => ref
                      .read(leadsControllerProvider.notifier)
                      .filterByStatus(status),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(leadsControllerProvider.notifier).refresh(),
              child: leadsAsync.when(
                loading: () => const LoadingView.skeleton(),
                error: (error, _) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: 400,
                      child: ErrorView(
                        message: error.toString(),
                        onRetry: () => ref
                            .read(leadsControllerProvider.notifier)
                            .refresh(),
                      ),
                    ),
                  ],
                ),
                data: (state) {
                  if (state.leads.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: 400,
                          child: EmptyView(
                            title: state.hasActiveFilters
                                ? 'No matching leads'
                                : 'No leads yet',
                            message: state.hasActiveFilters
                                ? 'Try adjusting your search query or status filter.'
                                : 'Assigned CRM leads will appear here.',
                            icon: state.hasActiveFilters
                                ? Icons.search_off_rounded
                                : Icons.people_outline_rounded,
                            actionLabel:
                                state.hasActiveFilters ? 'Clear filters' : null,
                            onAction: state.hasActiveFilters
                                ? () => ref
                                    .read(leadsControllerProvider.notifier)
                                    .resetFilters()
                                : null,
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: state.leads.length + 1,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.sm + 4),
                    itemBuilder: (context, index) {
                      if (index < state.leads.length) {
                        final lead = state.leads[index];
                        return LeadCard(
                          lead: lead,
                          onTap: () => context.push(
                            Routes.leadDetailsPath(lead.id),
                          ),
                        );
                      }

                      if (state.isLoadingMore) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          child: Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            ),
                          ),
                        );
                      }

                      if (state.loadMoreError != null) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          child: Center(
                            child: OutlinedButton.icon(
                              onPressed: () => ref
                                  .read(leadsControllerProvider.notifier)
                                  .loadMore(),
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Failed to load more · Retry'),
                            ),
                          ),
                        );
                      }

                      if (!state.hasMore) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          child: Text(
                            'Showing all ${state.leads.length} of ${state.totalCount} leads',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        );
                      }

                      return const SizedBox(height: AppSpacing.lg);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}