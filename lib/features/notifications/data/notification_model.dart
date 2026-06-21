import 'package:equatable/equatable.dart';

enum NotificationType { application, jobMatch, message, system }

class NotificationModel extends Equatable {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;
  final String? relatedId; // jobId / applicationId, used for tap navigation

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.isRead = false,
    required this.createdAt,
    this.relatedId,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json, String id) {
    return NotificationModel(
      id: id,
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      type: NotificationType.values.firstWhere((t) => t.name == json['type'], orElse: () => NotificationType.system),
      isRead: json['isRead'] ?? false,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      relatedId: json['relatedId'],
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'body': body,
        'type': type.name,
        'isRead': isRead,
        'createdAt': createdAt.toIso8601String(),
        'relatedId': relatedId,
      };

  @override
  List<Object?> get props => [id, isRead];
}
