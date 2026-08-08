import '../utils/firestore_values.dart';

class AssignmentModel {
  const AssignmentModel({
    required this.id,
    required this.title,
    required this.subject,
    required this.description,
    required this.dueDate,
    required this.maxMarks,
    required this.submissionCount,
    this.teacherId,
  });

  final String id;
  final String title;
  final String subject;
  final String description;
  final DateTime dueDate;
  final int maxMarks;
  final int submissionCount;
  final String? teacherId;

  factory AssignmentModel.fromMap(String id, Map<String, Object?> map) {
    return AssignmentModel(
      id: id,
      title: map['title'] as String? ?? '',
      subject: map['subject'] as String? ?? '',
      description: map['description'] as String? ?? '',
      dueDate: readFirestoreDate(map['dueDate']),
      maxMarks: map['maxMarks'] as int? ?? 0,
      submissionCount: map['submissionCount'] as int? ?? 0,
      teacherId: map['teacherId'] as String?,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'title': title,
    'subject': subject,
    'description': description,
    'dueDate': dueDate,
    'maxMarks': maxMarks,
    'submissionCount': submissionCount,
    'teacherId': teacherId,
  };

  AssignmentModel copyWith({int? submissionCount}) {
    return AssignmentModel(
      id: id,
      title: title,
      subject: subject,
      description: description,
      dueDate: dueDate,
      maxMarks: maxMarks,
      submissionCount: submissionCount ?? this.submissionCount,
      teacherId: teacherId,
    );
  }
}
