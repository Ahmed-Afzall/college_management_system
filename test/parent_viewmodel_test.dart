import 'package:flutter_test/flutter_test.dart';

import 'package:college_management_system/models/activity_model.dart';
import 'package:college_management_system/models/attendance_model.dart';
import 'package:college_management_system/models/grade_model.dart';
import 'package:college_management_system/services/parent_service.dart';
import 'package:college_management_system/viewmodels/parent_viewmodel.dart';

void main() {
  test('parent view model exposes child progress data', () {
    final ParentViewModel viewModel = ParentViewModel(
      parentService: _FakeParentService(),
    );

    expect(viewModel.studentName, 'Aarav Sharma');
    expect(viewModel.attendance.percentage, greaterThan(90));
    expect(viewModel.gradeAverage, greaterThan(80));
    expect(viewModel.activities, isNotEmpty);
  });
}

class _FakeParentService extends ParentService {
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
      id: 'grade_1',
      subject: 'Mathematics',
      assessment: 'Quiz',
      score: 18,
      maximumScore: 20,
      gradedAt: DateTime(2026),
      feedback: 'Good work',
    ),
  ];

  @override
  List<ActivityModel> get activities => <ActivityModel>[
    ActivityModel(
      id: 'activity_1',
      title: 'Grade published',
      description: 'A grade was published.',
      occurredAt: DateTime(2026),
      type: ActivityType.grade,
    ),
  ];
}
