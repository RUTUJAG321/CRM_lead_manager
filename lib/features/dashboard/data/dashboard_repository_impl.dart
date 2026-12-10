import '../../../core/constants/storage_keys.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/storage/cache_service.dart';
import '../domain/dashboard_repository.dart';
import 'dashboard_model.dart';
import 'mock_dashboard_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(
    this._remote,
    this._cache, {
    Future<bool> Function()? isOfflineCheck,
  }) : _isOfflineCheck = isOfflineCheck;

  final MockDashboardDataSource _remote;
  final CacheService _cache;
  final Future<bool> Function()? _isOfflineCheck;

  @override
  Future<DashboardData> getDashboard() async {
    final offline = await (_isOfflineCheck?.call() ?? Future.value(false));
    if (offline) {
      final cached = await _readCache();
      if (cached != null) return cached;
      throw const NetworkException('Offline and no cached dashboard data.');
    }

    try {
      final data = await _remote.fetch();
      await _cache.writeJson(StorageKeys.dashboardCache, data.toJson());
      return data;
    } catch (e) {
      final mapped = ErrorMapper.map(e);
      if (mapped is NetworkException) {
        final cached = await _readCache();
        if (cached != null) return cached;
      }
      throw mapped;
    }
  }

  Future<DashboardData?> _readCache() async {
    final raw = await _cache.readJson(StorageKeys.dashboardCache);
    if (raw is! Map<String, dynamic>) return null;
    try {
      return DashboardData.fromJson(raw);
    } catch (_) {
      return null;
    }
  }
}
