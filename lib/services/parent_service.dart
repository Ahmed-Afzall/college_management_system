// ignore_for_file: prefer_initializing_formals

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/activity_model.dart';
import '../models/attendance_model.dart';
import '../models/grade_model.dart';
import 'firestore_service.dart';
import 'demo_data_service.dart';

class ParentService {
  ParentService({
    FirestoreService? firestoreService,
    FirebaseAuth? auth,
    bool demoMode = false,
  }) : _firestore = firestoreService,
       _auth = auth,
       _demoMode = demoMode {
    if (_demoMode) {
      _studentId = 'demo_student';
      _studentName = 'Aarav Sharma';
      _studentClass = 'Grade 10 · Section A';
      _attendance = DemoData.attendance();
      _grades = DemoData.studentGrades();
      _activities = DemoData.parentActivities();
    }
  }

  ParentService.demo() : this(demoMode: true);

  final FirestoreService? _firestore;
  final FirebaseAuth? _auth;
  final bool _demoMode;
  String _studentId = '';
  String _studentName = 'Student';
  String _studentClass = '';
  AttendanceModel _attendance = const AttendanceModel(
    presentDays: 0,
    totalDays: 0,
    monthLabel: 'This term',
  );
  List<GradeModel> _grades = <GradeModel>[];
  List<ActivityModel> _activities = <ActivityModel>[];

  FirestoreService get _database => _firestore ?? FirestoreService();
  String get _userId => (_auth ?? FirebaseAuth.instance).currentUser!.uid;
  String get studentName => _studentName;
  String get studentClass => _studentClass;
  AttendanceModel get attendance => _attendance;
  List<GradeModel> get grades => List.unmodifiable(_grades);
  List<ActivityModel> get activities => List.unmodifiable(_activities);

  Future<void> load() async {
    if (_demoMode) return;
    final DocumentSnapshot<Object?> profile = await _database.readDocument(
      'users/$_userId',
    );
    final Map<String, Object?> profileData = profile.data() is Map
        ? Map<String, Object?>.from(profile.data()! as Map)
        : <String, Object?>{};
    _studentId = profileData['studentId'] as String? ?? '';
    if (_studentId.isEmpty) {
      return;
    }
    final DocumentSnapshot<Object?> student = await _database.readDocument(
      'users/$_studentId',
    );
    final Map<String, Object?> studentData = student.data() is Map
        ? Map<String, Object?>.from(student.data()! as Map)
        : <String, Object?>{};
    _studentName = studentData['displayName'] as String? ?? 'Student';
    _studentClass = studentData['className'] as String? ?? '';
    final DocumentSnapshot<Object?> attendance = await _database.readDocument(
      'users/$_studentId/attendance/current',
    );
    final Map<String, Object?> attendanceData = attendance.data() is Map
        ? Map<String, Object?>.from(attendance.data()! as Map)
        : <String, Object?>{};
    _attendance = AttendanceModel.fromMap(attendanceData);
    _grades = await _database.readCollection(
      path: 'users/$_studentId/grades',
      fromMap: GradeModel.fromMap,
    );
    _activities = await _database.readCollection(
      path: 'users/$_studentId/activities',
      fromMap: ActivityModel.fromMap,
    );
  }
}
