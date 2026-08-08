import 'package:flutter_test/flutter_test.dart';

import 'package:college_management_system/models/announcement_model.dart';
import 'package:college_management_system/models/assignment_model.dart';
import 'package:college_management_system/models/submission_model.dart';
import 'package:college_management_system/services/teacher_service.dart';
import 'package:college_management_system/viewmodels/teacher_viewmodel.dart';

void main() {
  test('teacher view model creates and exposes a local assignment', () async {
    final TeacherViewModel viewModel = TeacherViewModel(
      teacherService: _FakeTeacherService(),
    );
    final int originalCount = viewModel.assignments.length;

    final bool created = await viewModel.createAssignment(
      title: 'Reading reflection',
      subject: 'English · Grade 9',
      description: 'Write a reflection on the assigned chapter.',
      dueDate: DateTime(2026, 9, 1),
      maxMarks: 15,
    );

    expect(created, isTrue);
    expect(viewModel.assignments, hasLength(originalCount + 1));
    expect(viewModel.assignments.first.title, 'Reading reflection');
  });

  test('teacher view model grades a submission', () async {
    final TeacherViewModel viewModel = TeacherViewModel(
      teacherService: _FakeTeacherService(),
    );
    final SubmissionModel submission = viewModel.submissions.firstWhere(
      (SubmissionModel item) => item.status == SubmissionStatus.pending,
    );

    final bool saved = await viewModel.gradeSubmission(
      submissionId: submission.id,
      grade: 19,
      feedback: 'Well explained and submitted on time.',
    );

    final SubmissionModel graded = viewModel.submissions.firstWhere(
      (SubmissionModel item) => item.id == submission.id,
    );
    expect(saved, isTrue);
    expect(graded.status, SubmissionStatus.graded);
    expect(graded.grade, 19);
  });
}

class _FakeTeacherService extends TeacherService {
  _FakeTeacherService()
    : _assignments = <AssignmentModel>[],
      _submissions = <SubmissionModel>[
        SubmissionModel(
          id: 'submission_1',
          assignmentId: 'assignment_1',
          assignmentTitle: 'Linear Equations',
          studentName: 'Aarav Sharma',
          submittedAt: DateTime(2026),
          status: SubmissionStatus.pending,
        ),
      ],
      _announcements = <AnnouncementModel>[];

  final List<AssignmentModel> _assignments;
  final List<SubmissionModel> _submissions;
  final List<AnnouncementModel> _announcements;

  @override
  List<AssignmentModel> get assignments => _assignments;

  @override
  List<SubmissionModel> get submissions => _submissions;

  @override
  List<AnnouncementModel> get announcements => _announcements;

  @override
  Future<void> createAssignment(AssignmentModel assignment) async =>
      _assignments.insert(0, assignment);

  @override
  Future<void> gradeSubmission({
    required String submissionId,
    required int grade,
    required String feedback,
  }) async {
    final int index = _submissions.indexWhere(
      (SubmissionModel item) => item.id == submissionId,
    );
    _submissions[index] = _submissions[index].copyWith(
      status: SubmissionStatus.graded,
      grade: grade,
      feedback: feedback,
    );
  }

  @override
  Future<void> publishAnnouncement(AnnouncementModel announcement) async =>
      _announcements.insert(0, announcement);
}
