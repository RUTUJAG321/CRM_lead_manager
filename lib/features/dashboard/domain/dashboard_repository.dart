import 'package:crm_lead_manager/features/dashboard/data/dashboard_model.dart';
import '../data/dashboard_model.dart';

abstract class DashboardRepository {
  Future<DashboardData> getDashboard();
}
