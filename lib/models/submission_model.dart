import '../utils/firestore_values.dart';

enum SubmissionStatus { pending, graded }

class SubmissionModel {
  const SubmissionModel({
    required this.id,
    required this.assignmentId,
    required this.assignmentTitle,
    required this.studentName,
    required this.submittedAt,
    required this.status,
    this.grade,
    this.feedback,
  });

  final String id;
  final String assignmentId;
  final String assignmentTitle;
  final String studentName;
  final DateTime submittedAt;
  final SubmissionStatus status;
  final int? grade;
  final String? feedback;

  factory SubmissionModel.fromMap(String id, Map<String, Object?> map) {
    return SubmissionModel(
      id: id,
      assignmentId: map['assignmentId'] as String? ?? '',
      assignmentTitle: map['assignmentTitle'] as String? ?? '',
      studentName: map['studentName'] as String? ?? '',
      submittedAt: readFirestoreDate(map['submittedAt']),
      status: map['status'] == 'graded'
          ? SubmissionStatus.graded
          : SubmissionStatus.pending,
      grade: map['grade'] as int?,
      feedback: map['feedback'] as String?,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'assignmentId': assignmentId,
    'assignmentTitle': assignmentTitle,
    'studentName': studentName,
    'submittedAt': submittedAt,
    'status': status.name,
    'grade': grade,
    'feedback': feedback,
  };

  SubmissionModel copyWith({
    SubmissionStatus? status,
    int? grade,
    String? feedback,
  }) {
    return SubmissionModel(
      id: id,
      assignmentId: assignmentId,
      assignmentTitle: assignmentTitle,
      studentName: studentName,
      submittedAt: submittedAt,
      status: status ?? this.status,
      grade: grade ?? this.grade,
      feedback: feedback ?? this.feedback,
    );
  }
}
