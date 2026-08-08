import 'package:flutter_test/flutter_test.dart';

import 'package:college_management_system/models/assignment_model.dart';
import 'package:college_management_system/models/grade_model.dart';
import 'package:college_management_system/models/notification_model.dart';
import 'package:college_management_system/services/student_service.dart';
import 'package:college_management_system/viewmodels/student_viewmodel.dart';

void main() {
  test('student view model records a local assignment upload', () async {
    final StudentViewModel viewModel = StudentViewModel(
      studentService: _FakeStudentService(),
    );
    final String assignmentId = viewModel.assignments.first.id;

    final bool uploaded = await viewModel.uploadAssignment(
      assignmentId: assignmentId,
      fileName: 'analysis.pdf',
      note: 'Completed assignment attached.',
    );

    expect(uploaded, isTrue);
    expect(viewModel.isSubmitted(assignmentId), isTrue);
    expect(viewModel.unreadNotificationCount, greaterThan(0));
  });

  test('student view model marks notifications as read', () async {
    final StudentViewModel viewModel = StudentViewModel(
      studentService: _FakeStudentService(),
    );

    await viewModel.markAllNotificationsRead();

    expect(viewModel.unreadNotificationCount, 0);
  });
}

class _FakeStudentService extends StudentService {
  _FakeStudentService()
    : _assignments = <AssignmentModel>[
        AssignmentModel(
          id: 'assignment_1',
          title: 'Literary Analysis',
          subject: 'English',
          description: 'Analyse the story.',
          dueDate: DateTime(2026, 9, 1),
          maxMarks: 25,
          submissionCount: 0,
        ),
      ],
      _grades = <GradeModel>[],
      _notifications = <NotificationModel>[
        NotificationModel(
          id: 'notification_1',
          title: 'Update',
          message: 'A new update is available.',
          createdAt: DateTime(2026),
          isRead: false,
        ),
      ];

  final List<AssignmentModel> _assignments;
  final List<GradeModel> _grades;
  final List<NotificationModel> _notifications;
  final Set<String> _submitted = <String>{};

  @override
  List<AssignmentModel> get assignments => _assignments;

  @override
  List<GradeModel> get grades => _grades;

  @override
  List<NotificationModel> get notifications => _notifications;

  @override
  bool isSubmitted(String assignmentId) => _submitted.contains(assignmentId);

  @override
  Future<void> uploadAssignment({
    required String assignmentId,
    required String fileName,
    required String note,
  }) async {
    _submitted.add(assignmentId);
    _notifications.insert(
      0,
      NotificationModel(
        id: 'submitted',
        title: 'Submitted',
        message: 'Submitted',
        createdAt: DateTime(2026),
        isRead: false,
      ),
    );
  }

  @override
  Future<void> markNotificationRead(String notificationId) async {
    final int index = _notifications.indexWhere(
      (NotificationModel item) => item.id == notificationId,
    );
    if (index >= 0) {
      _notifications[index] = NotificationModel(
        id: _notifications[index].id,
        title: _notifications[index].title,
        message: _notifications[index].message,
        createdAt: _notifications[index].createdAt,
        isRead: true,
      );
    }
  }

  @override
  Future<void> markAllNotificationsRead() async {
    for (final NotificationModel notification in List<NotificationModel>.from(
      _notifications,
    )) {
      await markNotificationRead(notification.id);
    }
  }
}
