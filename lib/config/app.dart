import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/parent_viewmodel.dart';
import '../viewmodels/student_viewmodel.dart';
import '../viewmodels/teacher_viewmodel.dart';
import '../services/parent_service.dart';
import '../services/student_service.dart';
import '../services/teacher_service.dart';
import 'routes.dart';
import 'theme.dart';

class CollegeApp extends StatelessWidget {
  const CollegeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthenticationViewModel>(
          create: (_) => AuthenticationViewModel(),
        ),
        ChangeNotifierProvider<TeacherViewModel>(
          create: (_) =>
              TeacherViewModel(teacherService: TeacherService.demo()),
        ),
        ChangeNotifierProvider<StudentViewModel>(
          create: (_) =>
              StudentViewModel(studentService: StudentService.demo()),
        ),
        ChangeNotifierProvider<ParentViewModel>(
          create: (_) => ParentViewModel(parentService: ParentService.demo()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'College Management System',
        theme: AppTheme.light,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
  }
}
