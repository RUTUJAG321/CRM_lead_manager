import '../../../core/constants/storage_keys.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/storage/cache_service.dart';
import '../domain/lead.dart';
import '../domain/lead_note.dart';
import '../domain/lead_repository.dart';
import '../domain/lead_status.dart';
import '../domain/paged_leads.dart';
import 'lead_model.dart';
import 'mock_lead_datasource.dart';

class LeadRepositoryImpl implements LeadRepository {
  LeadRepositoryImpl(
    this._remote,
    this._cache, {
    Future<bool> Function()? isOfflineCheck,
  }) : _isOfflineCheck = isOfflineCheck;

  final MockLeadDataSource _remote;
  final CacheService _cache;
  final Future<bool> Function()? _isOfflineCheck;

  @override
  Future<PagedLeads> getLeads({
    String query = '',
    LeadStatus? status,
    int page = 1,
    int pageSize = 10,
  }) async {
    final offline = await (_isOfflineCheck?.call() ?? Future.value(false));
    if (offline) {
      return _readFromCache(
        query: query,
        status: status,
        page: page,
        pageSize: pageSize,
      );
    }

    try {
      final result = await _remote.fetchLeads(
        query: query,
        status: status,
        page: page,
        pageSize: pageSize,
      );

      // Persist full snapshot when loading initial unfiltered page so offline browsing works.
      if (page == 1 && query.trim().isEmpty && status == null) {
        await _saveSnapshotToCache();
      }
      return result;
    } catch (e) {
      final mapped = ErrorMapper.map(e);
      if (mapped is NetworkException) {
        final cached = await _tryReadFromCache(
          query: query,
          status: status,
          page: page,
          pageSize: pageSize,
        );
        if (cached != null) return cached;
      }
      throw mapped;
    }
  }

  @override
  Future<Lead> getLeadById(String id) async {
    final offline = await (_isOfflineCheck?.call() ?? Future.value(false));
    if (offline) {
      final cached = await _loadCachedList();
      final match = cached.where((l) => l.id == id).firstOrNull;
      if (match != null) return match;
      throw const NetworkException('Lead is not available offline.');
    }

    try {
      return await _remote.fetchLeadById(id);
    } catch (e) {
      final mapped = ErrorMapper.map(e);
      if (mapped is NetworkException) {
        final cached = await _loadCachedList();
        final match = cached.where((l) => l.id == id).firstOrNull;
        if (match != null) return match;
      }
      throw mapped;
    }
  }

  @override
  Future<Lead> updateLead(Lead lead) async {
    try {
      final updated = await _remote.updateLead(LeadModel.fromEntity(lead));
      await _saveSnapshotToCache();
      return updated;
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  @override
  Future<Lead> updateLeadStatus(String id, LeadStatus status) async {
    try {
      final updated = await _remote.updateLeadStatus(id, status);
      await _saveSnapshotToCache();
      return updated;
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  @override
  Future<LeadNote> addNote(
    String leadId, {
    required String content,
    required String authorName,
  }) async {
    try {
      final note = await _remote.addNote(
        leadId,
        content: content,
        authorName: authorName,
      );
      await _saveSnapshotToCache();
      return note;
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<void> _saveSnapshotToCache() async {
    final jsonList =
        _remote.allLeadsSnapshot.map((lead) => lead.toJson()).toList();
    await _cache.writeJson(StorageKeys.leadsCache, jsonList);
  }

  Future<List<LeadModel>> _loadCachedList() async {
    final raw = await _cache.readJson(StorageKeys.leadsCache);
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(LeadModel.fromJson)
        .toList();
  }

  Future<PagedLeads> _readFromCache({
    required String query,
    required LeadStatus? status,
    required int page,
    required int pageSize,
  }) async {
    final cached = await _tryReadFromCache(
      query: query,
      status: status,
      page: page,
      pageSize: pageSize,
    );
    if (cached != null) return cached;
    throw const NetworkException('You are offline with no cached leads yet.');
  }

  Future<PagedLeads?> _tryReadFromCache({
    required String query,
    required LeadStatus? status,
    required int page,
    required int pageSize,
  }) async {
    final cached = await _loadCachedList();
    if (cached.isEmpty) return null;

    final filtered = MockLeadDataSource.filterLeads(
      cached,
      query: query,
      status: status,
    );

    final start = (page - 1) * pageSize;
    if (start >= filtered.length) {
      return PagedLeads(
        items: const [],
        page: page,
        pageSize: pageSize,
        totalCount: filtered.length,
        hasMore: false,
      );
    }

    final end = (start + pageSize).clamp(0, filtered.length);
    return PagedLeads(
      items: filtered.sublist(start, end),
      page: page,
      pageSize: pageSize,
      totalCount: filtered.length,
      hasMore: end < filtered.length,
    );
  }
}
