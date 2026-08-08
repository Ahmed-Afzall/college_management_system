import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/assignment_model.dart';
import '../models/grade_model.dart';
import '../models/notification_model.dart';
import '../services/student_service.dart';

class StudentViewModel extends ChangeNotifier {
  StudentViewModel({StudentService? studentService})
    : _studentService = studentService ?? StudentService() {
    if (studentService == null) {
      unawaited(load());
    }
  }

  final StudentService _studentService;
  bool _isSaving = false;
  String? _errorMessage;

  List<AssignmentModel> get assignments => _studentService.assignments;
  List<GradeModel> get grades => _studentService.grades;
  List<NotificationModel> get notifications => _studentService.notifications;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  int get unreadNotificationCount => notifications
      .where((NotificationModel notification) => !notification.isRead)
      .length;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _studentService.load();
      _errorMessage = null;
    } catch (_) {
      _errorMessage = 'Unable to load student data. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  AssignmentModel? assignmentById(String assignmentId) {
    for (final AssignmentModel assignment in assignments) {
      if (assignment.id == assignmentId) {
        return assignment;
      }
    }
    return null;
  }

  bool isSubmitted(String assignmentId) =>
      _studentService.isSubmitted(assignmentId);

  Future<bool> uploadAssignment({
    required String assignmentId,
    required String fileName,
    required String note,
  }) {
    return _save(
      () => _studentService.uploadAssignment(
        assignmentId: assignmentId,
        fileName: fileName,
        note: note,
      ),
    );
  }

  Future<void> markNotificationRead(String notificationId) async {
    await _studentService.markNotificationRead(notificationId);
    notifyListeners();
  }

  Future<void> markAllNotificationsRead() async {
    await _studentService.markAllNotificationsRead();
    notifyListeners();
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
      _errorMessage = 'Unable to save your submission. Please try again.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
