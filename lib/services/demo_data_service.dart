import '../models/activity_model.dart';
import '../models/announcement_model.dart';
import '../models/assignment_model.dart';
import '../models/attendance_model.dart';
import '../models/grade_model.dart';
import '../models/notification_model.dart';
import '../models/submission_model.dart';

/// Realistic, deterministic-enough content for the local internship demo.
/// Firebase-backed services remain the default outside demo-mode composition.
abstract final class DemoData {
  static DateTime get _today => DateTime.now();

  static List<AssignmentModel> teacherAssignments() {
    final DateTime today = _today;
    const List<String> titles = <String>[
      'Quadratic Equations Practice',
      'Cell Structure Report',
      'World War II Research Brief',
      'Newton’s Laws Lab Journal',
      'Poetry Analysis Portfolio',
      'Database Design Challenge',
      'Probability and Statistics Quiz',
      'Climate Change Case Study',
      'Organic Chemistry Worksheet',
      'Indian Constitution Presentation',
      'Geometry Construction Task',
      'End-Term Revision Planner',
    ];
    const List<String> subjects = <String>[
      'Mathematics · Grade 10',
      'Biology · Grade 11',
      'History · Grade 10',
      'Physics · Grade 11',
      'English · Grade 10',
      'Computer Science · Grade 12',
      'Mathematics · Grade 11',
      'Geography · Grade 10',
      'Chemistry · Grade 12',
      'Civics · Grade 10',
      'Mathematics · Grade 10',
      'All classes · Grade 10',
    ];
    const List<int> marks = <int>[
      20,
      25,
      30,
      25,
      20,
      30,
      25,
      20,
      30,
      25,
      20,
      40,
    ];
    const List<int> submissions = <int>[
      28,
      24,
      22,
      26,
      20,
      18,
      25,
      21,
      17,
      23,
      29,
      12,
    ];
    return List<AssignmentModel>.generate(
      titles.length,
      (int index) => AssignmentModel(
        id: 'demo_assignment_${index + 1}',
        title: titles[index],
        subject: subjects[index],
        description:
            'Complete the ${titles[index].toLowerCase()} and submit your work before the deadline.',
        dueDate: today.add(Duration(days: index + 1)),
        maxMarks: marks[index],
        submissionCount: submissions[index],
        teacherId: 'demo_teacher',
      ),
    );
  }

  static List<SubmissionModel> teacherSubmissions() {
    final DateTime now = _today;
    const List<String> names = <String>[
      'Aarav Sharma',
      'Diya Patel',
      'Kabir Singh',
      'Meera Nair',
      'Rohan Das',
    ];
    const List<String> assignments = <String>[
      'Quadratic Equations Practice',
      'Cell Structure Report',
      'World War II Research Brief',
      'Newton’s Laws Lab Journal',
      'Poetry Analysis Portfolio',
    ];
    return List<SubmissionModel>.generate(
      names.length,
      (int index) => SubmissionModel(
        id: 'demo_submission_${index + 1}',
        assignmentId: 'demo_assignment_${index + 1}',
        assignmentTitle: assignments[index],
        studentName: names[index],
        submittedAt: now.subtract(Duration(hours: index * 4 + 2)),
        status: index < 4 ? SubmissionStatus.pending : SubmissionStatus.graded,
        grade: index < 4 ? null : 18,
        feedback: index < 4
            ? null
            : 'Clear explanation and strong supporting work.',
      ),
    );
  }

  static List<AnnouncementModel> announcements() {
    final DateTime now = _today;
    const List<String> titles = <String>[
      'Mid-term review schedule',
      'Library hours extended',
      'Science exhibition registrations',
      'Attendance reminder',
      'Career guidance workshop',
      'Sports day practice schedule',
    ];
    return List<AnnouncementModel>.generate(
      titles.length,
      (int index) => AnnouncementModel(
        id: 'demo_announcement_${index + 1}',
        title: titles[index],
        message: 'Please review the latest campus update and plan accordingly.',
        audience: index.isEven ? 'My classes' : 'All students',
        publishedAt: now.subtract(Duration(days: index)),
      ),
    );
  }

  static List<AssignmentModel> studentAssignments() {
    final List<AssignmentModel> assignments = teacherAssignments()
        .take(7)
        .toList();
    return assignments
        .map((AssignmentModel assignment) => assignment.copyWith())
        .toList();
  }

  static List<GradeModel> studentGrades() {
    final DateTime now = _today;
    const List<String> subjects = <String>[
      'Mathematics',
      'Biology',
      'English',
      'Physics',
      'History',
      'Computer Science',
    ];
    const List<int> scores = <int>[18, 22, 17, 23, 19, 27];
    const List<int> maximums = <int>[20, 25, 20, 25, 25, 30];
    return List<GradeModel>.generate(
      subjects.length,
      (int index) => GradeModel(
        id: 'demo_grade_${index + 1}',
        subject: subjects[index],
        assessment: index.isEven ? 'Unit assessment' : 'Project submission',
        score: scores[index],
        maximumScore: maximums[index],
        gradedAt: now.subtract(Duration(days: index + 1)),
        feedback: index == 0
            ? 'Excellent problem-solving approach.'
            : 'Good progress. Keep building on this work.',
      ),
    );
  }

  static List<NotificationModel> studentNotifications() {
    final DateTime now = _today;
    return <NotificationModel>[
      NotificationModel(
        id: 'demo_notification_1',
        title: 'New assignment posted',
        message: 'Quadratic Equations Practice is due tomorrow.',
        createdAt: now.subtract(const Duration(hours: 2)),
        isRead: false,
      ),
      NotificationModel(
        id: 'demo_notification_2',
        title: 'Grade published',
        message: 'Your Mathematics unit assessment has been graded.',
        createdAt: now.subtract(const Duration(days: 1)),
        isRead: false,
      ),
      NotificationModel(
        id: 'demo_notification_3',
        title: 'Class announcement',
        message: 'The library will remain open until 8 PM this week.',
        createdAt: now.subtract(const Duration(days: 2)),
        isRead: true,
      ),
      NotificationModel(
        id: 'demo_notification_4',
        title: 'Submission received',
        message: 'Your Cell Structure Report was submitted successfully.',
        createdAt: now.subtract(const Duration(days: 3)),
        isRead: true,
      ),
      NotificationModel(
        id: 'demo_notification_5',
        title: 'Workshop reminder',
        message: 'Career guidance workshop begins Friday at 11 AM.',
        createdAt: now.subtract(const Duration(days: 4)),
        isRead: true,
      ),
    ];
  }

  static AttendanceModel attendance() => const AttendanceModel(
    presentDays: 43,
    totalDays: 46,
    monthLabel: 'This term',
  );

  static List<ActivityModel> parentActivities() {
    final DateTime now = _today;
    return <ActivityModel>[
      ActivityModel(
        id: 'demo_activity_1',
        title: 'Mathematics assessment graded',
        description: 'A score of 18 out of 20 was recorded.',
        occurredAt: now.subtract(const Duration(days: 1)),
        type: ActivityType.grade,
      ),
      ActivityModel(
        id: 'demo_activity_2',
        title: 'Attendance recorded',
        description: 'Present for all scheduled classes this week.',
        occurredAt: now.subtract(const Duration(days: 2)),
        type: ActivityType.attendance,
      ),
      ActivityModel(
        id: 'demo_activity_3',
        title: 'New assignment posted',
        description: 'Quadratic Equations Practice is due tomorrow.',
        occurredAt: now.subtract(const Duration(days: 3)),
        type: ActivityType.assignment,
      ),
      ActivityModel(
        id: 'demo_activity_4',
        title: 'Teacher remark added',
        description: 'Excellent participation during the science lab.',
        occurredAt: now.subtract(const Duration(days: 4)),
        type: ActivityType.grade,
      ),
      ActivityModel(
        id: 'demo_activity_5',
        title: 'Class announcement',
        description: 'Career guidance workshop details are available.',
        occurredAt: now.subtract(const Duration(days: 5)),
        type: ActivityType.announcement,
      ),
      ActivityModel(
        id: 'demo_activity_6',
        title: 'Project submitted',
        description: 'The Cell Structure Report was submitted on time.',
        occurredAt: now.subtract(const Duration(days: 6)),
        type: ActivityType.assignment,
      ),
    ];
  }
}
