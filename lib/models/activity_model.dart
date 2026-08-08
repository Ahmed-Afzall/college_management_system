import '../utils/firestore_values.dart';

enum ActivityType { assignment, grade, attendance, announcement }

class ActivityModel {
  const ActivityModel({
    required this.id,
    required this.title,
    required this.description,
    required this.occurredAt,
    required this.type,
  });

  final String id;
  final String title;
  final String description;
  final DateTime occurredAt;
  final ActivityType type;

  factory ActivityModel.fromMap(String id, Map<String, Object?> map) {
    return ActivityModel(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      occurredAt: readFirestoreDate(map['occurredAt']),
      type: ActivityType.values.firstWhere(
        (ActivityType value) => value.name == map['type'],
        orElse: () => ActivityType.announcement,
      ),
    );
  }
}
