import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/announcement_model.dart';
import '../models/assignment_model.dart';
import '../models/submission_model.dart';
import '../services/teacher_service.dart';

class TeacherViewModel extends ChangeNotifier {
  TeacherViewModel({TeacherService? teacherService})
    : _teacherService = teacherService ?? TeacherService() {
    if (teacherService == null) {
      unawaited(load());
    }
  }

  final TeacherService _teacherService;
  bool _isSaving = false;
  String? _errorMessage;

  List<AssignmentModel> get assignments => _teacherService.assignments;
  List<SubmissionModel> get submissions => _teacherService.submissions;
  List<AnnouncementModel> get announcements => _teacherService.announcements;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  int get pendingSubmissionCount => submissions
      .where(
        (SubmissionModel submission) =>
            submission.status == SubmissionStatus.pending,
      )
      .length;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _teacherService.load();
      _errorMessage = null;
    } catch (_) {
      _errorMessage = 'Unable to load teacher data. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<SubmissionModel> submissionsFor(String assignmentId) {
    return submissions
        .where(
          (SubmissionModel submission) =>
              submission.assignmentId == assignmentId,
        )
        .toList();
  }

  Future<bool> createAssignment({
    required String title,
    required String subject,
    required String description,
    required DateTime dueDate,
    required int maxMarks,
  }) async {
    return _save(() async {
      await _teacherService.createAssignment(
        AssignmentModel(
          id: 'assignment_${DateTime.now().microsecondsSinceEpoch}',
          title: title.trim(),
          subject: subject.trim(),
          description: description.trim(),
          dueDate: dueDate,
          maxMarks: maxMarks,
          submissionCount: 0,
        ),
      );
    });
  }

  Future<bool> gradeSubmission({
    required String submissionId,
    required int grade,
    required String feedback,
  }) {
    return _save(
      () => _teacherService.gradeSubmission(
        submissionId: submissionId,
        grade: grade,
        feedback: feedback.trim(),
      ),
    );
  }

  Future<bool> publishAnnouncement({
    required String title,
    required String message,
    required String audience,
  }) {
    return _save(
      () => _teacherService.publishAnnouncement(
        AnnouncementModel(
          id: 'announcement_${DateTime.now().microsecondsSinceEpoch}',
          title: title.trim(),
          message: message.trim(),
          audience: audience,
          publishedAt: DateTime.now(),
        ),
      ),
    );
  }

  Future<bool> _save(Future<void> Function() action) async {
    if (_isSaving) {
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (_) {
      _errorMessage = 'Your changes could not be saved. Please try again.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
