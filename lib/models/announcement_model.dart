import '../utils/firestore_values.dart';

class AnnouncementModel {
  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.message,
    required this.audience,
    required this.publishedAt,
  });

  final String id;
  final String title;
  final String message;
  final String audience;
  final DateTime publishedAt;

  factory AnnouncementModel.fromMap(String id, Map<String, Object?> map) {
    return AnnouncementModel(
      id: id,
      title: map['title'] as String? ?? '',
      message: map['message'] as String? ?? '',
      audience: map['audience'] as String? ?? '',
      publishedAt: readFirestoreDate(map['publishedAt']),
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'title': title,
    'message': message,
    'audience': audience,
    'publishedAt': publishedAt,
  };
}
