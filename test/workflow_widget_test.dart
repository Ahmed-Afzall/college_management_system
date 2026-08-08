import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:college_management_system/config/theme.dart';
import 'package:college_management_system/viewmodels/auth_viewmodel.dart';
import 'package:college_management_system/viewmodels/parent_viewmodel.dart';
import 'package:college_management_system/viewmodels/student_viewmodel.dart';
import 'package:college_management_system/viewmodels/teacher_viewmodel.dart';
import 'package:college_management_system/views/auth/login_screen.dart';
import 'package:college_management_system/views/parent/parent_dashboard.dart';
import 'package:college_management_system/views/student/student_dashboard.dart';
import 'package:college_management_system/views/teacher/create_assignment.dart';

import 'fakes.dart';

Widget _testApp({
  required Widget child,
  List<NavigatorObserver> observers = const <NavigatorObserver>[],
}) {
  return MaterialApp(
    theme: AppTheme.light,
    navigatorObservers: observers,
    home: child,
  );
}

void main() {
  testWidgets('login validates credentials and navigates to the dashboard', (
    WidgetTester tester,
  ) async {
    final _RecordingObserver observer = _RecordingObserver();
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthenticationViewModel>(
        create: (_) => AuthenticationViewModel(
          authenticationService: FakeAuthenticationService(),
        ),
        child: MaterialApp(
          theme: AppTheme.light,
          navigatorObservers: <NavigatorObserver>[observer],
          home: const LoginScreen(),
          routes: <String, WidgetBuilder>{
            '/student-dashboard': (_) =>
                const Scaffold(body: Text('Student dashboard')),
          },
        ),
      ),
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'student@college.edu',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secure1');
    await tester.ensureVisible(find.text('Log in'));
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Student dashboard'), findsOneWidget);
  });

  testWidgets('teacher creates an assignment through the form', (
    WidgetTester tester,
  ) async {
    final FakeTeacherService service = FakeTeacherService();
    await tester.pumpWidget(
      ChangeNotifierProvider<TeacherViewModel>(
        create: (_) => TeacherViewModel(teacherService: service),
        child: _testApp(child: const CreateAssignmentScreen()),
      ),
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Reading Reflection',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'English · Grade 10',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'Write a reflection.',
    );
    await tester.tap(find.text('Create assignment'));
    await tester.pumpAndSettle();

    expect(service.assignments.single.title, 'Reading Reflection');
  });

  testWidgets('student dashboard displays an assignment from its service', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<StudentViewModel>(
        create: (_) => StudentViewModel(studentService: FakeStudentService()),
        child: _testApp(child: const StudentDashboard()),
      ),
    );

    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Literary Analysis'), findsAtLeastNWidgets(1));
    expect(find.text('English · Grade 10'), findsAtLeastNWidgets(1));
  });

  testWidgets('parent dashboard displays student progress', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<ParentViewModel>(
        create: (_) => ParentViewModel(parentService: FakeParentService()),
        child: _testApp(child: const ParentDashboard()),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.textContaining('Aarav Sharma'), findsOneWidget);
    expect(find.text('93%'), findsAtLeastNWidgets(1));
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Algebra Quiz graded'), findsOneWidget);
  });
}

class _RecordingObserver extends NavigatorObserver {
  bool didPushRoute = false;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    didPushRoute = true;
    super.didPush(route, previousRoute);
  }
}
