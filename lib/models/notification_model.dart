import '../utils/firestore_values.dart';

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.isRead,
  });

  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  factory NotificationModel.fromMap(String id, Map<String, Object?> map) {
    return NotificationModel(
      id: id,
      title: map['title'] as String? ?? '',
      message: map['message'] as String? ?? '',
      createdAt: readFirestoreDate(map['createdAt']),
      isRead: map['isRead'] as bool? ?? false,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'title': title,
    'message': message,
    'createdAt': createdAt,
    'isRead': isRead,
  };

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      message: message,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
    );
  }
}
