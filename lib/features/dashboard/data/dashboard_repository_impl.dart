import '../domain/dashboard_repository.dart';
import 'dashboard_model.dart';
import 'mock_dashboard_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._remote);
  final MockDashboardDataSource _remote;

  @override
  Future<DashboardData> getDashboard() => _remote.fetch();
}