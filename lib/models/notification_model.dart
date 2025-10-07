import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType { event, announcement, reminder, alert, achievement, absence }

class NotificationModel {
  final String id;
  final String schoolId;
  final String recipientId; // Parent user ID
  final String title;
  final String message;
  final NotificationType type;
  final String? relatedEventId; // Reference to event if applicable
  final String? relatedChildId; // Reference to child if applicable
  final Map<String, dynamic>? metadata; // Additional data
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;
  final bool isActive;

  NotificationModel({
    required this.id,
    required this.schoolId,
    required this.recipientId,
    required this.title,
    required this.message,
    required this.type,
    this.relatedEventId,
    this.relatedChildId,
    this.metadata,
    this.isRead = false,
    required this.createdAt,
    this.readAt,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'schoolId': schoolId,
      'recipientId': recipientId,
      'title': title,
      'message': message,
      'type': type.toString().split('.').last,
      'relatedEventId': relatedEventId,
      'relatedChildId': relatedChildId,
      'metadata': metadata,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
      'readAt': readAt != null ? Timestamp.fromDate(readAt!) : null,
      'isActive': isActive,
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] ?? '',
      schoolId: map['schoolId'] ?? '',
      recipientId: map['recipientId'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      type: NotificationType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => NotificationType.announcement,
      ),
      relatedEventId: map['relatedEventId'],
      relatedChildId: map['relatedChildId'],
      metadata: map['metadata'],
      isRead: map['isRead'] ?? false,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      readAt: map['readAt'] != null ? (map['readAt'] as Timestamp).toDate() : null,
      isActive: map['isActive'] ?? true,
    );
  }

  NotificationModel copyWith({
    String? id,
    String? schoolId,
    String? recipientId,
    String? title,
    String? message,
    NotificationType? type,
    String? relatedEventId,
    String? relatedChildId,
    Map<String, dynamic>? metadata,
    bool? isRead,
    DateTime? createdAt,
    DateTime? readAt,
    bool? isActive,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      recipientId: recipientId ?? this.recipientId,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      relatedEventId: relatedEventId ?? this.relatedEventId,
      relatedChildId: relatedChildId ?? this.relatedChildId,
      metadata: metadata ?? this.metadata,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      isActive: isActive ?? this.isActive,
    );
  }
}