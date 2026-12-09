import 'package:flutter/material.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../data/dashboard_model.dart';

class RecentActivityTile extends StatelessWidget {
  const RecentActivityTile({super.key, required this.activity});
  final Activity activity;

  IconData get _icon => switch (activity.type) {
        ActivityType.call => Icons.call_outlined,
        ActivityType.email => Icons.email_outlined,
        ActivityType.status => Icons.swap_horiz,
        ActivityType.note => Icons.note_alt_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.primaryContainer,
        child: Icon(_icon, color: theme.colorScheme.onPrimaryContainer, size: 20),
      ),
      title: Text(activity.title),
      subtitle: Text(activity.subtitle),
      trailing: Text(
        DateFormatter.relative(activity.time),
        style: theme.textTheme.bodySmall,
      ),
    );
  }
}