import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../models/activity_model.dart';
import '../../viewmodels/parent_viewmodel.dart';
import '../../widgets/dashboard_card.dart';
import '../../widgets/dashboard_charts.dart';
import '../../widgets/dashboard_components.dart';

class ParentDashboard extends StatelessWidget {
  const ParentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final ParentViewModel viewModel = context.watch<ParentViewModel>();
    final bool isWide = MediaQuery.sizeOf(context).width >= 700;
    return Scaffold(
      appBar: DashboardAppBar(
        title: 'Campus Hub',
        initials: 'PA',
        notificationCount: viewModel.activities.length,
        onNotificationTap: () =>
            Navigator.of(context).pushNamed(AppRoutes.activityTimeline),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            DashboardWelcomeCard(
              greeting: 'Good morning, Parent',
              subtitle:
                  '${viewModel.studentName} is making steady progress this term.',
              initials: 'PA',
              roleLabel: 'Family workspace',
            ),
            const SizedBox(height: 24),
            GridView.count(
              crossAxisCount: isWide ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: isWide ? 1.25 : 1.18,
              children: <Widget>[
                DashboardStatCard(
                  label: 'Attendance',
                  value:
                      '${viewModel.attendance.percentage.toStringAsFixed(0)}%',
                  icon: Icons.fact_check_outlined,
                  accentColor: const Color(0xFF2764C2),
                ),
                DashboardStatCard(
                  label: 'Average',
                  value: '${viewModel.gradeAverage.toStringAsFixed(0)}%',
                  icon: Icons.workspace_premium_outlined,
                  accentColor: const Color(0xFFE07A35),
                ),
                DashboardStatCard(
                  label: 'Results',
                  value: '${viewModel.grades.length}',
                  icon: Icons.assignment_turned_in_outlined,
                  accentColor: const Color(0xFF168A73),
                ),
                DashboardStatCard(
                  label: 'Activity',
                  value: '${viewModel.activities.length}',
                  icon: Icons.timeline_outlined,
                  accentColor: const Color(0xFF7B4FC6),
                ),
              ],
            ),
            const SizedBox(height: 24),
            AttendanceDonutChart(attendance: viewModel.attendance),
            const SizedBox(height: 24),
            const DashboardSectionHeader(title: 'Quick Actions'),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: isWide ? 3 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: isWide ? 1.28 : 1.05,
              children: <Widget>[
                DashboardActionCard(
                  title: 'Progress',
                  description: 'Academic overview',
                  icon: Icons.insights_outlined,
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.studentProgress),
                ),
                DashboardActionCard(
                  title: 'Grades',
                  description: 'Review results',
                  icon: Icons.workspace_premium_outlined,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.parentGrades),
                ),
                DashboardActionCard(
                  title: 'Activity',
                  description: 'School updates',
                  icon: Icons.timeline_outlined,
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.activityTimeline),
                ),
              ],
            ),
            const SizedBox(height: 24),
            DashboardSectionHeader(
              title: 'Recent Activity',
              actionLabel: 'View all',
              onAction: () =>
                  Navigator.of(context).pushNamed(AppRoutes.activityTimeline),
            ),
            const SizedBox(height: 8),
            ...viewModel.activities
                .take(2)
                .map((activity) => _ActivityCard(activity: activity)),
            const SizedBox(height: 12),
            const DashboardSectionHeader(title: 'Teacher remarks'),
            const SizedBox(height: 8),
            DashboardActivityTile(
              title: 'A positive week in class',
              subtitle:
                  'Aarav is participating confidently and submitting work on time.',
              icon: Icons.forum_outlined,
              onTap: () =>
                  Navigator.of(context).pushNamed(AppRoutes.studentProgress),
            ),
            const SizedBox(height: 24),
            const DashboardSectionHeader(title: 'Upcoming focus'),
            const SizedBox(height: 8),
            DashboardActivityTile(
              title: 'Quadratic Equations Practice',
              subtitle: 'Due tomorrow · Mathematics · Grade 10',
              icon: Icons.event_available_outlined,
              onTap: () =>
                  Navigator.of(context).pushNamed(AppRoutes.studentProgress),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.activity});

  final ActivityModel activity;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(child: Icon(_iconFor(activity.type))),
        title: Text(activity.title),
        subtitle: Text(
          activity.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  IconData _iconFor(ActivityType type) => switch (type) {
    ActivityType.assignment => Icons.assignment_outlined,
    ActivityType.grade => Icons.workspace_premium_outlined,
    ActivityType.attendance => Icons.fact_check_outlined,
    ActivityType.announcement => Icons.campaign_outlined,
  };
}
