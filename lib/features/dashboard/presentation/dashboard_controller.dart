import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/connectivity_provider.dart';
import '../../../core/storage/cache_service.dart';
import '../../leads/data/mock_lead_datasource.dart';
import '../data/dashboard_model.dart';
import '../data/dashboard_repository_impl.dart';
import '../data/mock_dashboard_datasource.dart';
import '../domain/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final leadDataSource = ref.watch(mockLeadDataSourceProvider);
  final cache = ref.watch(cacheServiceProvider);
  final connectivity = ref.watch(connectivityProvider);

  return DashboardRepositoryImpl(
    MockDashboardDataSource(leadDataSource: leadDataSource),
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

final dashboardProvider = FutureProvider<DashboardData>(
  (ref) => ref.watch(dashboardRepositoryProvider).getDashboard(),
);
