import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/activity_model.dart';
import '../../viewmodels/parent_viewmodel.dart';
import '../../widgets/app_state_card.dart';

class ActivityTimelineScreen extends StatelessWidget {
  const ActivityTimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<ActivityModel> activities = context
        .watch<ParentViewModel>()
        .activities;
    return Scaffold(
      appBar: AppBar(title: const Text('Activity Timeline')),
      body: SafeArea(
        top: false,
        child: activities.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: AppStateCard.empty(
                    title: 'No recent activity',
                    message:
                        'Academic and attendance updates will appear here.',
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(24),
                itemCount: activities.length,
                itemBuilder: (BuildContext context, int index) {
                  final ActivityModel activity = activities[index];
                  final bool isLast = index == activities.length - 1;
                  return _TimelineItem(activity: activity, isLast: isLast);
                },
              ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.activity, required this.isLast});

  final ActivityModel activity;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 44,
            child: Column(
              children: <Widget>[
                CircleAvatar(
                  backgroundColor: colors.secondaryContainer,
                  foregroundColor: colors.onSecondaryContainer,
                  child: Icon(_iconFor(activity.type)),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: colors.outlineVariant),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        activity.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(activity.description),
                      const SizedBox(height: 10),
                      Text(
                        _timeLabel(activity.occurredAt),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(ActivityType type) {
    return switch (type) {
      ActivityType.assignment => Icons.assignment_outlined,
      ActivityType.grade => Icons.workspace_premium_outlined,
      ActivityType.attendance => Icons.fact_check_outlined,
      ActivityType.announcement => Icons.campaign_outlined,
    };
  }

  String _timeLabel(DateTime date) {
    final Duration elapsed = DateTime.now().difference(date);
    if (elapsed.inDays == 0) return 'Today';
    if (elapsed.inDays == 1) return 'Yesterday';
    return '${elapsed.inDays} days ago';
  }
}
