import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/dashboard_model.dart';
import '../data/dashboard_repository_impl.dart';
import '../data/mock_dashboard_datasource.dart';
import '../domain/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepositoryImpl(MockDashboardDataSource()),
);

final dashboardProvider = FutureProvider<DashboardData>(
  (ref) => ref.watch(dashboardRepositoryProvider).getDashboard(),
);