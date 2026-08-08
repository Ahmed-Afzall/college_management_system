import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../viewmodels/student_viewmodel.dart';
import '../../widgets/dashboard_card.dart';
import '../../widgets/dashboard_components.dart';
import '../../widgets/student_assignment_card.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final StudentViewModel viewModel = context.watch<StudentViewModel>();
    final bool isWide = MediaQuery.sizeOf(context).width >= 700;
    final int submitted = viewModel.assignments
        .where((item) => viewModel.isSubmitted(item.id))
        .length;
    final double average = viewModel.grades.isEmpty
        ? 0
        : viewModel.grades
                  .map((item) => item.percentage)
                  .reduce((a, b) => a + b) /
              viewModel.grades.length;
    return Scaffold(
      appBar: DashboardAppBar(
        title: 'Campus Hub',
        initials: 'ST',
        notificationCount: viewModel.unreadNotificationCount,
        onNotificationTap: () =>
            Navigator.of(context).pushNamed(AppRoutes.notifications),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            const DashboardWelcomeCard(
              greeting: 'Good morning, Student',
              subtitle: 'Stay focused and keep your coursework on track.',
              initials: 'ST',
              roleLabel: 'Student workspace',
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
                  label: 'Assignments',
                  value: '${viewModel.assignments.length}',
                  icon: Icons.assignment_outlined,
                  accentColor: const Color(0xFF2764C2),
                ),
                DashboardStatCard(
                  label: 'Submitted',
                  value: '$submitted',
                  icon: Icons.task_alt_outlined,
                  accentColor: const Color(0xFF168A73),
                ),
                DashboardStatCard(
                  label: 'Average',
                  value: '${average.toStringAsFixed(0)}%',
                  icon: Icons.workspace_premium_outlined,
                  accentColor: const Color(0xFFE07A35),
                ),
                DashboardStatCard(
                  label: 'Updates',
                  value: '${viewModel.unreadNotificationCount}',
                  icon: Icons.notifications_outlined,
                  accentColor: const Color(0xFF7B4FC6),
                ),
              ],
            ),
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
                  title: 'Assignments',
                  description: 'Review work',
                  icon: Icons.assignment_outlined,
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.assignmentDetails,
                    arguments: viewModel.assignments.first.id,
                  ),
                ),
                DashboardActionCard(
                  title: 'Grades',
                  description: 'View feedback',
                  icon: Icons.workspace_premium_outlined,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.grades),
                ),
                DashboardActionCard(
                  title: 'Notifications',
                  description: 'See updates',
                  icon: Icons.notifications_outlined,
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.notifications),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const DashboardSectionHeader(title: 'Recent Activity'),
            const SizedBox(height: 8),
            ...viewModel.assignments
                .take(2)
                .map(
                  (assignment) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: StudentAssignmentCard(
                      assignment: assignment,
                      isSubmitted: viewModel.isSubmitted(assignment.id),
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.assignmentDetails,
                        arguments: assignment.id,
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 24),
            DashboardSectionHeader(
              title: 'Upcoming deadlines',
              actionLabel: 'View all',
              onAction: () => Navigator.of(context).pushNamed(
                AppRoutes.assignmentDetails,
                arguments: viewModel.assignments.first.id,
              ),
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
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.assignmentDetails,
                        arguments: assignment.id,
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 14),
            const DashboardSectionHeader(title: 'Latest updates'),
            const SizedBox(height: 8),
            ...viewModel.notifications
                .take(2)
                .map(
                  (notification) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DashboardActivityTile(
                      title: notification.title,
                      subtitle: notification.message,
                      icon: Icons.notifications_active_outlined,
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.notifications),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
