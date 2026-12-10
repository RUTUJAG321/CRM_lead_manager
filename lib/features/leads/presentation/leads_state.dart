import 'package:equatable/equatable.dart';
import '../domain/lead.dart';
import '../domain/lead_status.dart';

class LeadsState extends Equatable {
  const LeadsState({
    this.leads = const [],
    this.query = '',
    this.selectedStatus,
    this.page = 1,
    this.hasMore = false,
    this.totalCount = 0,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<Lead> leads;
  final String query;
  final LeadStatus? selectedStatus;
  final int page;
  final bool hasMore;
  final int totalCount;
  final bool isLoadingMore;
  final String? loadMoreError;

  bool get hasActiveFilters => query.trim().isNotEmpty || selectedStatus != null;

  LeadsState copyWith({
    List<Lead>? leads,
    String? query,
    LeadStatus? selectedStatus,
    bool clearStatus = false,
    int? page,
    bool? hasMore,
    int? totalCount,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return LeadsState(
      leads: leads ?? this.leads,
      query: query ?? this.query,
      selectedStatus:
          clearStatus ? null : (selectedStatus ?? this.selectedStatus),
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      totalCount: totalCount ?? this.totalCount,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearLoadMoreError
          ? null
          : (loadMoreError ?? this.loadMoreError),
    );
  }

  @override
  List<Object?> get props => [
        leads,
        query,
        selectedStatus,
        page,
        hasMore,
        totalCount,
        isLoadingMore,
        loadMoreError,
      ];
}
