import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/activity_model.dart';
import '../models/attendance_model.dart';
import '../models/grade_model.dart';
import '../services/parent_service.dart';

class ParentViewModel extends ChangeNotifier {
  ParentViewModel({ParentService? parentService})
    : _parentService = parentService ?? ParentService() {
    if (parentService == null) {
      unawaited(load());
    }
  }

  final ParentService _parentService;

  String get studentName => _parentService.studentName;
  String get studentClass => _parentService.studentClass;
  AttendanceModel get attendance => _parentService.attendance;
  List<GradeModel> get grades => _parentService.grades;
  List<ActivityModel> get activities => _parentService.activities;
  bool _isLoading = false;
  String? _errorMessage;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _parentService.load();
      _errorMessage = null;
    } catch (_) {
      _errorMessage = 'Unable to load parent data. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  double get gradeAverage {
    if (grades.isEmpty) {
      return 0;
    }
    return grades
            .map((GradeModel grade) => grade.percentage)
            .reduce((a, b) => a + b) /
        grades.length;
  }
}
