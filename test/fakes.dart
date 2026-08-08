import 'package:college_management_system/models/activity_model.dart';
import 'package:college_management_system/models/announcement_model.dart';
import 'package:college_management_system/models/assignment_model.dart';
import 'package:college_management_system/models/attendance_model.dart';
import 'package:college_management_system/models/grade_model.dart';
import 'package:college_management_system/models/notification_model.dart';
import 'package:college_management_system/models/submission_model.dart';
import 'package:college_management_system/models/user_model.dart';
import 'package:college_management_system/services/auth_service.dart';
import 'package:college_management_system/services/parent_service.dart';
import 'package:college_management_system/services/student_service.dart';
import 'package:college_management_system/services/teacher_service.dart';

class FakeAuthenticationService extends AuthenticationService {
  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    return UserModel(id: 'user-1', email: email, role: role);
  }
}

class FakeTeacherService extends TeacherService {
  FakeTeacherService()
    : assignments = <AssignmentModel>[],
      submissions = <SubmissionModel>[],
      announcements = <AnnouncementModel>[];

  @override
  final List<AssignmentModel> assignments;

  @override
  final List<SubmissionModel> submissions;

  @override
  final List<AnnouncementModel> announcements;

  @override
  Future<void> createAssignment(AssignmentModel assignment) async {
    assignments.insert(0, assignment);
  }

  @override
  Future<void> gradeSubmission({
    required String submissionId,
    required int grade,
    required String feedback,
  }) async {}

  @override
  Future<void> publishAnnouncement(AnnouncementModel announcement) async {
    announcements.insert(0, announcement);
  }
}

class FakeStudentService extends StudentService {
  FakeStudentService()
    : assignments = <AssignmentModel>[
        AssignmentModel(
          id: 'assignment-1',
          title: 'Literary Analysis',
          subject: 'English · Grade 10',
          description: 'Analyse the assigned story.',
          dueDate: DateTime(2026, 9, 1),
          maxMarks: 25,
          submissionCount: 0,
        ),
      ],
      grades = <GradeModel>[],
      notifications = <NotificationModel>[];

  @override
  final List<AssignmentModel> assignments;

  @override
  final List<GradeModel> grades;

  @override
  final List<NotificationModel> notifications;

  final Set<String> _submittedIds = <String>{};

  @override
  bool isSubmitted(String assignmentId) => _submittedIds.contains(assignmentId);

  @override
  Future<void> uploadAssignment({
    required String assignmentId,
    required String fileName,
    required String note,
  }) async {
    _submittedIds.add(assignmentId);
  }

  @override
  Future<void> markNotificationRead(String notificationId) async {}

  @override
  Future<void> markAllNotificationsRead() async {}
}

class FakeParentService extends ParentService {
  @override
  String get studentName => 'Aarav Sharma';

  @override
  String get studentClass => 'Grade 10';

  @override
  AttendanceModel get attendance => const AttendanceModel(
    presentDays: 42,
    totalDays: 45,
    monthLabel: 'This term',
  );

  @override
  List<GradeModel> get grades => <GradeModel>[
    GradeModel(
      id: 'grade-1',
      subject: 'Mathematics',
      assessment: 'Algebra Quiz',
      score: 18,
      maximumScore: 20,
      gradedAt: DateTime(2026, 8, 1),
      feedback: 'Excellent work.',
    ),
  ];

  @override
  List<ActivityModel> get activities => <ActivityModel>[
    ActivityModel(
      id: 'activity-1',
      title: 'Algebra Quiz graded',
      description: 'A score was recorded.',
      occurredAt: DateTime(2026, 8, 1),
      type: ActivityType.grade,
    ),
  ];
}
