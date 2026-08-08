// ignore_for_file: prefer_initializing_formals

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/assignment_model.dart';
import '../models/grade_model.dart';
import '../models/notification_model.dart';
import 'firestore_service.dart';
import 'storage_service.dart';
import 'demo_data_service.dart';

class StudentService {
  StudentService({
    FirestoreService? firestoreService,
    StorageService? storageService,
    FirebaseAuth? auth,
    bool demoMode = false,
  }) : _firestore = firestoreService,
       _storage = storageService,
       _auth = auth,
       _demoMode = demoMode {
    if (_demoMode) {
      _assignments = DemoData.studentAssignments();
      _grades = DemoData.studentGrades();
      _notifications = DemoData.studentNotifications();
      _uploadedAssignmentIds.addAll(<String>{
        'demo_assignment_2',
        'demo_assignment_4',
      });
    }
  }

  StudentService.demo() : this(demoMode: true);

  final FirestoreService? _firestore;
  final StorageService? _storage;
  final FirebaseAuth? _auth;
  final bool _demoMode;
  List<AssignmentModel> _assignments = <AssignmentModel>[];
  List<GradeModel> _grades = <GradeModel>[];
  List<NotificationModel> _notifications = <NotificationModel>[];
  final Set<String> _uploadedAssignmentIds = <String>{};

  FirestoreService get _database => _firestore ?? FirestoreService();
  String get _userId => (_auth ?? FirebaseAuth.instance).currentUser!.uid;

  List<AssignmentModel> get assignments => List.unmodifiable(_assignments);
  List<GradeModel> get grades => List.unmodifiable(_grades);
  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications);
  bool isSubmitted(String assignmentId) =>
      _uploadedAssignmentIds.contains(assignmentId);

  Future<void> load() async {
    if (_demoMode) return;
    _assignments = await _database.readCollection(
      path: 'assignments',
      fromMap: AssignmentModel.fromMap,
    );
    _grades = await _database.readCollection(
      path: 'users/$_userId/grades',
      fromMap: GradeModel.fromMap,
    );
    _notifications = await _database.readCollection(
      path: 'users/$_userId/notifications',
      fromMap: NotificationModel.fromMap,
    );
    final List<Map<String, Object?>> submissions = await _readSubmissionIds();
    _uploadedAssignmentIds
      ..clear()
      ..addAll(
        submissions.map(
          (Map<String, Object?> item) => item['assignmentId']! as String,
        ),
      );
  }

  Future<void> uploadAssignment({
    required String assignmentId,
    required String fileName,
    required String note,
  }) async {
    if (_demoMode) {
      if (!_assignments.any(
        (AssignmentModel item) => item.id == assignmentId,
      )) {
        throw StateError('Assignment not found.');
      }
      _uploadedAssignmentIds.add(assignmentId);
      _notifications.insert(
        0,
        NotificationModel(
          id: 'demo_submission_${DateTime.now().microsecondsSinceEpoch}',
          title: 'Assignment submitted',
          message: 'Your work has been submitted successfully.',
          createdAt: DateTime.now(),
          isRead: false,
        ),
      );
      return;
    }
    final AssignmentModel assignment = _assignments.firstWhere(
      (AssignmentModel item) => item.id == assignmentId,
      orElse: () => throw StateError('Assignment not found.'),
    );
    final String fileUrl = await (_storage ?? StorageService())
        .uploadSubmissionMetadata(
          studentId: _userId,
          assignmentId: assignmentId,
          fileName: fileName.trim(),
          note: note.trim(),
        );
    final String submissionId = '${_userId}_$assignmentId';
    await _database.setDocument(
      path: 'submissions/$submissionId',
      data: <String, Object?>{
        'assignmentId': assignmentId,
        'assignmentTitle': assignment.title,
        'studentId': _userId,
        'studentName':
            (_auth ?? FirebaseAuth.instance).currentUser?.displayName ?? '',
        'teacherId': assignment.teacherId,
        'submittedAt': DateTime.now(),
        'status': 'pending',
        'fileName': fileName.trim(),
        'fileUrl': fileUrl,
        'note': note.trim(),
      },
    );
    await _database.setDocument(
      path: 'users/$_userId/notifications/submission_$submissionId',
      data: <String, Object?>{
        'title': 'Assignment submitted',
        'message': 'Your work has been submitted successfully.',
        'createdAt': DateTime.now(),
        'isRead': false,
      },
    );
    await load();
  }

  Future<void> markNotificationRead(String notificationId) {
    if (_demoMode) {
      final int index = _notifications.indexWhere(
        (NotificationModel item) => item.id == notificationId,
      );
      if (index >= 0) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
      }
      return Future<void>.value();
    }
    return _database.updateDocument(
      path: 'users/$_userId/notifications/$notificationId',
      data: <String, Object?>{'isRead': true},
    );
  }

  Future<void> markAllNotificationsRead() async {
    if (_demoMode) {
      for (int index = 0; index < _notifications.length; index++) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
      }
      return;
    }
    for (final NotificationModel notification in _notifications.where(
      (NotificationModel item) => !item.isRead,
    )) {
      await markNotificationRead(notification.id);
    }
    await load();
  }

  Future<List<Map<String, Object?>>> _readSubmissionIds() async {
    return _database.readCollection<Map<String, Object?>>(
      path: 'submissions',
      fromMap: (String id, Map<String, Object?> data) => <String, Object?>{
        ...data,
        'id': id,
      },
      queryBuilder: (Query<Map<String, dynamic>> query) =>
          query.where('studentId', isEqualTo: _userId),
    );
  }
}
