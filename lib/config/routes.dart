import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../views/auth/login_screen.dart';
import '../views/parent/parent_dashboard.dart';
import '../views/parent/activity_timeline.dart';
import '../views/parent/parent_grades.dart';
import '../views/parent/student_progress.dart';
import '../views/splash/splash_screen.dart';
import '../views/student/student_dashboard.dart';
import '../views/student/assignment_details.dart';
import '../views/student/grades_screen.dart';
import '../views/student/notifications_screen.dart';
import '../views/student/upload_assignment.dart';
import '../views/teacher/teacher_dashboard.dart';
import '../views/teacher/create_assignment.dart';
import '../views/teacher/grade_assignment.dart';
import '../views/teacher/publish_announcement.dart';
import '../views/teacher/submissions.dart';
import '../views/teacher/view_assignments.dart';

abstract final class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String teacherDashboard = '/teacher-dashboard';
  static const String studentDashboard = '/student-dashboard';
  static const String parentDashboard = '/parent-dashboard';
  static const String createAssignment = '/teacher/create-assignment';
  static const String viewAssignments = '/teacher/assignments';
  static const String submissions = '/teacher/submissions';
  static const String gradeAssignment = '/teacher/grade-assignment';
  static const String publishAnnouncement = '/teacher/publish-announcement';
  static const String assignmentDetails = '/student/assignment-details';
  static const String uploadAssignment = '/student/upload-assignment';
  static const String grades = '/student/grades';
  static const String notifications = '/student/notifications';
  static const String studentProgress = '/parent/student-progress';
  static const String parentGrades = '/parent/grades';
  static const String activityTimeline = '/parent/activity-timeline';

  static String dashboardFor(UserRole role) {
    return switch (role) {
      UserRole.teacher => teacherDashboard,
      UserRole.student => studentDashboard,
      UserRole.parent => parentDashboard,
    };
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      splash => const SplashScreen(),
      login => const LoginScreen(),
      teacherDashboard => const TeacherDashboard(),
      studentDashboard => const StudentDashboard(),
      parentDashboard => const ParentDashboard(),
      createAssignment => const CreateAssignmentScreen(),
      viewAssignments => const ViewAssignmentsScreen(),
      submissions => const SubmissionsScreen(),
      gradeAssignment => GradeAssignmentScreen(
        submissionId: settings.arguments! as String,
      ),
      publishAnnouncement => const PublishAnnouncementScreen(),
      assignmentDetails => AssignmentDetailsScreen(
        assignmentId: settings.arguments! as String,
      ),
      uploadAssignment => UploadAssignmentScreen(
        assignmentId: settings.arguments! as String,
      ),
      grades => const GradesScreen(),
      notifications => const NotificationsScreen(),
      studentProgress => const StudentProgressScreen(),
      parentGrades => const ParentGradesScreen(),
      activityTimeline => const ActivityTimelineScreen(),
      _ => const LoginScreen(),
    };

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (BuildContext context) => page,
    );
  }
}
