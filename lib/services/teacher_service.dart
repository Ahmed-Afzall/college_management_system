// ignore_for_file: prefer_initializing_formals

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/announcement_model.dart';
import '../models/assignment_model.dart';
import '../models/submission_model.dart';
import 'firestore_service.dart';
import 'demo_data_service.dart';

class TeacherService {
  TeacherService({
    FirestoreService? firestoreService,
    FirebaseAuth? auth,
    bool demoMode = false,
  }) : _firestore = firestoreService,
       _auth = auth,
       _demoMode = demoMode {
    if (_demoMode) {
      _assignments = DemoData.teacherAssignments();
      _submissions = DemoData.teacherSubmissions();
      _announcements = DemoData.announcements();
    }
  }

  TeacherService.demo() : this(demoMode: true);

  final FirestoreService? _firestore;
  final FirebaseAuth? _auth;
  final bool _demoMode;
  List<AssignmentModel> _assignments = <AssignmentModel>[];
  List<SubmissionModel> _submissions = <SubmissionModel>[];
  List<AnnouncementModel> _announcements = <AnnouncementModel>[];

  FirestoreService get _database => _firestore ?? FirestoreService();
  String get _userId => (_auth ?? FirebaseAuth.instance).currentUser!.uid;

  List<AssignmentModel> get assignments => List.unmodifiable(_assignments);
  List<SubmissionModel> get submissions => List.unmodifiable(_submissions);
  List<AnnouncementModel> get announcements =>
      List.unmodifiable(_announcements);

  Future<void> load() async {
    if (_demoMode) return;
    _assignments = await _database.readCollection(
      path: 'assignments',
      fromMap: AssignmentModel.fromMap,
      queryBuilder: (Query<Map<String, dynamic>> query) =>
          query.where('teacherId', isEqualTo: _userId),
    );
    _submissions = await _database.readCollection(
      path: 'submissions',
      fromMap: SubmissionModel.fromMap,
      queryBuilder: (Query<Map<String, dynamic>> query) =>
          query.where('teacherId', isEqualTo: _userId),
    );
    _announcements = await _database.readCollection(
      path: 'announcements',
      fromMap: AnnouncementModel.fromMap,
      queryBuilder: (Query<Map<String, dynamic>> query) =>
          query.where('teacherId', isEqualTo: _userId),
    );
  }

  Future<void> createAssignment(AssignmentModel assignment) async {
    if (_demoMode) {
      _assignments.insert(0, assignment);
      return;
    }
    await _database.setDocument(
      path: 'assignments/${assignment.id}',
      data: <String, Object?>{...assignment.toMap(), 'teacherId': _userId},
    );
    await load();
  }

  Future<void> gradeSubmission({
    required String submissionId,
    required int grade,
    required String feedback,
  }) async {
    if (_demoMode) {
      final int index = _submissions.indexWhere(
        (SubmissionModel item) => item.id == submissionId,
      );
      if (index < 0) throw StateError('Submission not found.');
      _submissions[index] = _submissions[index].copyWith(
        status: SubmissionStatus.graded,
        grade: grade,
        feedback: feedback,
      );
      return;
    }
    await _database.updateDocument(
      path: 'submissions/$submissionId',
      data: <String, Object?>{
        'status': SubmissionStatus.graded.name,
        'grade': grade,
        'feedback': feedback,
        'gradedAt': DateTime.now(),
      },
    );
    await load();
  }

  Future<void> publishAnnouncement(AnnouncementModel announcement) async {
    if (_demoMode) {
      _announcements.insert(0, announcement);
      return;
    }
    await _database.setDocument(
      path: 'announcements/${announcement.id}',
      data: <String, Object?>{...announcement.toMap(), 'teacherId': _userId},
    );
    await load();
  }
}
