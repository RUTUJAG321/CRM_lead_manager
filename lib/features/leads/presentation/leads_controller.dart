import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/network/connectivity_provider.dart';
import '../../../core/storage/cache_service.dart';
import '../../dashboard/presentation/dashboard_controller.dart';
import '../data/lead_repository_impl.dart';
import '../data/mock_lead_datasource.dart';
import '../domain/lead.dart';
import '../domain/lead_repository.dart';
import '../domain/lead_status.dart';
import 'leads_state.dart';

final leadRepositoryProvider = Provider<LeadRepository>((ref) {
  final dataSource = ref.watch(mockLeadDataSourceProvider);
  final cache = ref.watch(cacheServiceProvider);
  final connectivity = ref.watch(connectivityProvider);

  return LeadRepositoryImpl(
    dataSource,
    cache,
    isOfflineCheck: () async {
      try {
        final results = await connectivity.checkConnectivity();
        return resultsIndicateOffline(results);
      } catch (_) {
        return false;
      }
    },
  );
});

final leadsControllerProvider =
    AsyncNotifierProvider<LeadsController, LeadsState>(LeadsController.new);

class LeadsController extends AsyncNotifier<LeadsState> {
  static const int pageSize = 10;

  LeadRepository get _repo => ref.read(leadRepositoryProvider);
  int _requestSequence = 0;

  @override
  Future<LeadsState> build() async {
    return _fetchFirstPage(query: '', status: null);
  }

  Future<LeadsState> _fetchFirstPage({
    required String query,
    required LeadStatus? status,
  }) async {
    final paged = await _repo.getLeads(
      query: query,
      status: status,
      page: 1,
      pageSize: pageSize,
    );
    return LeadsState(
      leads: paged.items,
      query: query,
      selectedStatus: status,
      page: paged.page,
      hasMore: paged.hasMore,
      totalCount: paged.totalCount,
    );
  }

  Future<void> refresh() async {
    final current = state.valueOrNull;
    final query = current?.query ?? '';
    final status = current?.selectedStatus;
    final seq = ++_requestSequence;

    if (current == null) {
      state = const AsyncLoading();
    }

    try {
      final next = await _fetchFirstPage(query: query, status: status);
      if (seq == _requestSequence) {
        state = AsyncData(next);
      }
    } catch (e, st) {
      if (seq == _requestSequence) {
        state = AsyncError(ErrorMapper.map(e), st);
      }
    }
  }

  Future<void> search(String query) async {
    final trimmed = query.trim();
    final current = state.valueOrNull;
    if (current != null && current.query == trimmed) return;

    final status = current?.selectedStatus;
    final seq = ++_requestSequence;
    state = const AsyncLoading();

    try {
      final next = await _fetchFirstPage(query: trimmed, status: status);
      if (seq == _requestSequence) {
        state = AsyncData(next);
      }
    } catch (e, st) {
      if (seq == _requestSequence) {
        state = AsyncError(ErrorMapper.map(e), st);
      }
    }
  }

  Future<void> filterByStatus(LeadStatus? status) async {
    final current = state.valueOrNull;
    if (current != null && current.selectedStatus == status) return;

    final query = current?.query ?? '';
    final seq = ++_requestSequence;
    state = const AsyncLoading();

    try {
      final next = await _fetchFirstPage(query: query, status: status);
      if (seq == _requestSequence) {
        state = AsyncData(next);
      }
    } catch (e, st) {
      if (seq == _requestSequence) {
        state = AsyncError(ErrorMapper.map(e), st);
      }
    }
  }

  Future<void> resetFilters() async {
    final seq = ++_requestSequence;
    state = const AsyncLoading();
    try {
      final next = await _fetchFirstPage(query: '', status: null);
      if (seq == _requestSequence) {
        state = AsyncData(next);
      }
    } catch (e, st) {
      if (seq == _requestSequence) {
        state = AsyncError(ErrorMapper.map(e), st);
      }
    }
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    final seq = _requestSequence;
    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearLoadMoreError: true),
    );

    try {
      final nextPage = current.page + 1;
      final paged = await _repo.getLeads(
        query: current.query,
        status: current.selectedStatus,
        page: nextPage,
        pageSize: pageSize,
      );
      if (seq != _requestSequence) return;

      state = AsyncData(
        current.copyWith(
          leads: [...current.leads, ...paged.items],
          page: paged.page,
          hasMore: paged.hasMore,
          totalCount: paged.totalCount,
          isLoadingMore: false,
          clearLoadMoreError: true,
        ),
      );
    } catch (e) {
      if (seq != _requestSequence) return;
      final mapped = ErrorMapper.map(e);
      state = AsyncData(
        current.copyWith(
          isLoadingMore: false,
          loadMoreError: mapped.message,
        ),
      );
    }
  }

  void applyLeadUpdate(Lead updated) {
    final current = state.valueOrNull;
    if (current != null) {
      final matchesStatus = current.selectedStatus == null ||
          updated.status == current.selectedStatus;
      final updatedList = matchesStatus
          ? current.leads
              .map((l) => l.id == updated.id ? updated : l)
              .toList()
          : current.leads.where((l) => l.id != updated.id).toList();

      state = AsyncData(
        current.copyWith(
          leads: updatedList,
          totalCount: matchesStatus
              ? current.totalCount
              : (current.totalCount > 0 ? current.totalCount - 1 : 0),
        ),
      );
    }
    ref.invalidate(dashboardProvider);
  }
}
