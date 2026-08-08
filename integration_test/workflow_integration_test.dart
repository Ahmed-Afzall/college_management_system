import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';

import 'package:college_management_system/config/theme.dart';
import 'package:college_management_system/viewmodels/parent_viewmodel.dart';
import 'package:college_management_system/viewmodels/student_viewmodel.dart';
import 'package:college_management_system/viewmodels/teacher_viewmodel.dart';
import 'package:college_management_system/views/parent/parent_dashboard.dart';
import 'package:college_management_system/views/student/student_dashboard.dart';
import 'package:college_management_system/views/teacher/create_assignment.dart';

import '../test/fakes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('teacher-to-student assignment workflow', (
    WidgetTester tester,
  ) async {
    final FakeTeacherService teacherService = FakeTeacherService();
    await tester.pumpWidget(
      ChangeNotifierProvider<TeacherViewModel>(
        create: (_) => TeacherViewModel(teacherService: teacherService),
        child: MaterialApp(
          theme: AppTheme.light,
          home: const CreateAssignmentScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Quadratic Equations',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Mathematics · Grade 10',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'Complete the practice set.',
    );
    await tester.tap(find.text('Create assignment'));
    await tester.pumpAndSettle();
    expect(teacherService.assignments.single.title, 'Quadratic Equations');

    final FakeStudentService studentService = FakeStudentService();
    studentService.assignments.insert(0, teacherService.assignments.single);
    await tester.pumpWidget(
      ChangeNotifierProvider<StudentViewModel>(
        create: (_) => StudentViewModel(studentService: studentService),
        child: MaterialApp(
          theme: AppTheme.light,
          home: const StudentDashboard(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Quadratic Equations'), findsOneWidget);
  });

  testWidgets('parent workflow displays academic progress', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<ParentViewModel>(
        create: (_) => ParentViewModel(parentService: FakeParentService()),
        child: MaterialApp(
          theme: AppTheme.light,
          home: const ParentDashboard(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Aarav Sharma'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Algebra Quiz graded'), findsOneWidget);
  });
}
