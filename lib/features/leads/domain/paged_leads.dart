import 'package:equatable/equatable.dart';
import 'lead.dart';

class PagedLeads extends Equatable {
  const PagedLeads({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.hasMore,
  });

  final List<Lead> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final bool hasMore;

  @override
  List<Object?> get props => [items, page, pageSize, totalCount, hasMore];
}
