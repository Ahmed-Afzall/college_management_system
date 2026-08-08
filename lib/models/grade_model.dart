import '../utils/firestore_values.dart';

class GradeModel {
  const GradeModel({
    required this.id,
    required this.subject,
    required this.assessment,
    required this.score,
    required this.maximumScore,
    required this.gradedAt,
    required this.feedback,
  });

  final String id;
  final String subject;
  final String assessment;
  final int score;
  final int maximumScore;
  final DateTime gradedAt;
  final String feedback;

  factory GradeModel.fromMap(String id, Map<String, Object?> map) {
    return GradeModel(
      id: id,
      subject: map['subject'] as String? ?? '',
      assessment: map['assessment'] as String? ?? '',
      score: map['score'] as int? ?? 0,
      maximumScore: map['maximumScore'] as int? ?? 0,
      gradedAt: readFirestoreDate(map['gradedAt']),
      feedback: map['feedback'] as String? ?? '',
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'subject': subject,
    'assessment': assessment,
    'score': score,
    'maximumScore': maximumScore,
    'gradedAt': gradedAt,
    'feedback': feedback,
  };

  double get percentage => score / maximumScore * 100;
}
