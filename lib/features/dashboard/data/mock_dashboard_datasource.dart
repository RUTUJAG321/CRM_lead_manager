import 'dashboard_model.dart';

class MockDashboardDataSource {
  Future<DashboardData> fetch() async {
    await Future.delayed(const Duration(milliseconds: 900));
    final now = DateTime.now();
    return DashboardData(
      stats: const DashboardStats(
        total: 60,
        newLeads: 18,
        interested: 20,
        converted: 12,
      ),
      activities: [
        Activity(
          title: 'Called Amit Sharma',
          subtitle: 'Discussed pricing for premium plan',
          time: now.subtract(const Duration(minutes: 12)),
          type: ActivityType.call,
        ),
        Activity(
          title: 'Email sent to Priya Nair',
          subtitle: 'Shared product brochure',
          time: now.subtract(const Duration(hours: 1)),
          type: ActivityType.email,
        ),
        Activity(
          title: 'Rahul Verma marked Converted',
          subtitle: 'Status changed from Interested',
          time: now.subtract(const Duration(hours: 3)),
          type: ActivityType.status,
        ),
        Activity(
          title: 'Note added for Sneha Patil',
          subtitle: 'Follow up on Friday at 11 AM',
          time: now.subtract(const Duration(hours: 6)),
          type: ActivityType.note,
        ),
        Activity(
          title: 'Called Karan Mehta',
          subtitle: 'No answer, retry tomorrow',
          time: now.subtract(const Duration(days: 1)),
          type: ActivityType.call,
        ),
      ],
    );
  }
}