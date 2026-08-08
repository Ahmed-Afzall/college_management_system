import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../models/announcement_model.dart';
import '../../viewmodels/teacher_viewmodel.dart';
import '../../widgets/assignment_card.dart';
import '../../widgets/dashboard_card.dart';
import '../../widgets/dashboard_charts.dart';
import '../../widgets/dashboard_components.dart';

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final TeacherViewModel viewModel = context.watch<TeacherViewModel>();
    final bool isWide = MediaQuery.sizeOf(context).width >= 700;
    return Scaffold(
      appBar: DashboardAppBar(
        title: 'Campus Hub',
        initials: 'TE',
        notificationCount: viewModel.pendingSubmissionCount,
        onNotificationTap: () =>
            Navigator.of(context).pushNamed(AppRoutes.publishAnnouncement),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.of(context).pushNamed(AppRoutes.createAssignment),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Assignment'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: <Widget>[
            const DashboardWelcomeCard(
              greeting: 'Good morning, Teacher',
              subtitle: 'Your classroom overview is ready for today.',
              initials: 'TE',
              roleLabel: 'Teaching workspace',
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
                const DashboardStatCard(
                  label: 'Classes',
                  value: '04',
                  icon: Icons.groups_rounded,
                  accentColor: Color(0xFF2764C2),
                ),
                DashboardStatCard(
                  label: 'Assignments',
                  value: '${viewModel.assignments.length}',
                  icon: Icons.assignment_outlined,
                  accentColor: Color(0xFF7B4FC6),
                ),
                DashboardStatCard(
                  label: 'To grade',
                  value: '${viewModel.pendingSubmissionCount}',
                  icon: Icons.fact_check_outlined,
                  accentColor: Color(0xFFE07A35),
                ),
                DashboardStatCard(
                  label: 'Announcements',
                  value: '${viewModel.announcements.length}',
                  icon: Icons.campaign_outlined,
                  accentColor: Color(0xFF168A73),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const SubmissionTrendChart(),
            const SizedBox(height: 24),
            const DashboardSectionHeader(title: 'Quick Actions'),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: isWide ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: isWide ? 1.28 : 1.05,
              children: <Widget>[
                DashboardActionCard(
                  title: 'Create',
                  description: 'New assignment',
                  icon: Icons.add_task_outlined,
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.createAssignment),
                ),
                DashboardActionCard(
                  title: 'Assignments',
                  description: 'View all work',
                  icon: Icons.assignment_outlined,
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.viewAssignments),
                ),
                DashboardActionCard(
                  title: 'Submissions',
                  description: 'Review work',
                  icon: Icons.fact_check_outlined,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.submissions),
                ),
                DashboardActionCard(
                  title: 'Announce',
                  description: 'Share update',
                  icon: Icons.campaign_outlined,
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.publishAnnouncement),
                ),
              ],
            ),
            const SizedBox(height: 24),
            DashboardSectionHeader(
              title: 'Recent Activity',
              actionLabel: 'View all',
              onAction: () =>
                  Navigator.of(context).pushNamed(AppRoutes.viewAssignments),
            ),
            const SizedBox(height: 8),
            ...viewModel.assignments
                .take(2)
                .map(
                  (assignment) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AssignmentCard(
                      assignment: assignment,
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.submissions),
                    ),
                  ),
                ),
            const SizedBox(height: 24),
            DashboardSectionHeader(
              title: 'Upcoming deadlines',
              actionLabel: 'View all',
              onAction: () =>
                  Navigator.of(context).pushNamed(AppRoutes.viewAssignments),
            ),
            const SizedBox(height: 8),
            ...viewModel.assignments
                .where(
                  (assignment) => assignment.dueDate.isAfter(DateTime.now()),
                )
                .take(3)
                .map(
                  (assignment) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: UpcomingDeadlineCard(
                      assignment: assignment,
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.viewAssignments),
                    ),
                  ),
                ),
            const SizedBox(height: 14),
            const DashboardSectionHeader(title: 'Latest announcements'),
            const SizedBox(height: 8),
            ...viewModel.announcements
                .take(2)
                .map(
                  (AnnouncementModel announcement) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DashboardActivityTile(
                      title: announcement.title,
                      subtitle: announcement.message,
                      icon: Icons.campaign_outlined,
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
