enum ActivityType {
  call,
  email,
  status,
  note;

  static ActivityType fromName(String? value) {
    return ActivityType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ActivityType.note,
    );
  }
}

class DashboardStats {
  const DashboardStats({
    required this.total,
    required this.newLeads,
    required this.interested,
    required this.converted,
  });

  final int total;
  final int newLeads;
  final int interested;
  final int converted;

  factory DashboardStats.fromJson(Map<String, dynamic> json) => DashboardStats(
        total: json['total'] as int,
        newLeads: json['newLeads'] as int,
        interested: json['interested'] as int,
        converted: json['converted'] as int,
      );

  Map<String, dynamic> toJson() => {
        'total': total,
        'newLeads': newLeads,
        'interested': interested,
        'converted': converted,
      };
}

class Activity {
  const Activity({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.type,
  });

  final String title;
  final String subtitle;
  final DateTime time;
  final ActivityType type;

  factory Activity.fromJson(Map<String, dynamic> json) => Activity(
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        time: DateTime.parse(json['time'] as String),
        type: ActivityType.fromName(json['type'] as String?),
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'subtitle': subtitle,
        'time': time.toIso8601String(),
        'type': type.name,
      };
}

class DashboardData {
  const DashboardData({
    required this.stats,
    required this.activities,
  });

  final DashboardStats stats;
  final List<Activity> activities;

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
        stats: DashboardStats.fromJson(json['stats'] as Map<String, dynamic>),
        activities: (json['activities'] as List<dynamic>)
            .map((e) => Activity.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'stats': stats.toJson(),
        'activities': activities.map((a) => a.toJson()).toList(),
      };
}
