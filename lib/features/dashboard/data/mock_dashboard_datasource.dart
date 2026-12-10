import '../../../core/error/app_exception.dart';
import '../../leads/data/mock_lead_datasource.dart';
import 'dashboard_model.dart';

class MockDashboardDataSource {
  MockDashboardDataSource({
    MockLeadDataSource? leadDataSource,
    this.simulateError = false,
  }) : _leadDataSource = leadDataSource;

  final MockLeadDataSource? _leadDataSource;
  bool simulateError;

  Future<DashboardData> fetch() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (simulateError) {
      throw const ServerException('Could not load dashboard metrics.');
    }

    if (_leadDataSource != null) {
      return DashboardData(
        stats: _leadDataSource.computeStats(),
        activities: _leadDataSource.recentActivities(),
      );
    }

    final now = DateTime.now();
    return DashboardData(
      stats: const DashboardStats(
        total: 25,
        newLeads: 6,
        interested: 6,
        converted: 5,
      ),
      activities: [
        Activity(
          title: 'Called Amit Sharma',
          subtitle: 'Discussed annual enterprise seat pricing',
          time: now.subtract(const Duration(minutes: 14)),
          type: ActivityType.call,
        ),
        Activity(
          title: 'Email sent to Priya Nair',
          subtitle: 'Shared SOC-2 compliance & security brief',
          time: now.subtract(const Duration(hours: 1)),
          type: ActivityType.email,
        ),
        Activity(
          title: 'Rahul Verma marked Converted',
          subtitle: 'Signed 24-month CRM enterprise agreement',
          time: now.subtract(const Duration(hours: 3)),
          type: ActivityType.status,
        ),
        Activity(
          title: 'Note added for Sneha Patil',
          subtitle: 'Schedule technical walkthrough on Friday at 11 AM',
          time: now.subtract(const Duration(hours: 6)),
          type: ActivityType.note,
        ),
      ],
    );
  }
}
