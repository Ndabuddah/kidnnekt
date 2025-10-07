import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';
import '../models/event_model.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create a notification for an event
  Future<String> createEventNotification({
    required String parentId,
    required EventModel event,
  }) async {
    try {
      final notificationRef = _firestore.collection('notifications').doc();
      
      final notification = NotificationModel(
        id: notificationRef.id,
        schoolId: event.schoolId,
        recipientId: parentId,
        title: 'New Event: ${event.title}',
        message: _buildEventNotificationMessage(event),
        type: NotificationType.event,
        relatedEventId: event.id,
        createdAt: DateTime.now(),
        metadata: {
          'eventType': event.type.toString().split('.').last,
          'eventDate': event.startDate.toIso8601String(),
        },
      );
      
      await notificationRef.set(notification.toMap());
      return notificationRef.id;
    } catch (e) {
      throw Exception('Failed to create event notification: $e');
    }
  }

  // Create a general notification
  Future<String> createNotification({
    required String schoolId,
    required String recipientId,
    required String title,
    required String message,
    required NotificationType type,
    String? relatedEventId,
    String? relatedChildId,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final notificationRef = _firestore.collection('notifications').doc();
      
      final notification = NotificationModel(
        id: notificationRef.id,
        schoolId: schoolId,
        recipientId: recipientId,
        title: title,
        message: message,
        type: type,
        relatedEventId: relatedEventId,
        relatedChildId: relatedChildId,
        metadata: metadata,
        createdAt: DateTime.now(),
      );
      
      await notificationRef.set(notification.toMap());
      return notificationRef.id;
    } catch (e) {
      throw Exception('Failed to create notification: $e');
    }
  }

  // Get notifications for a user
  Future<List<NotificationModel>> getUserNotifications(String id, {
    required String userId,
    bool? isRead,
    int limit = 50,
  }) async {
    try {
      Query query = _firestore
          .collection('notifications')
          .where('recipientId', isEqualTo: userId)
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (isRead != null) {
        query = query.where('isRead', isEqualTo: isRead);
      }

      final querySnapshot = await query.get();
      
      return querySnapshot.docs
          .map((doc) => NotificationModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user notifications: $e');
    }
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .update({
        'isRead': true,
        'readAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  // Mark all notifications as read for a user
  Future<void> markAllAsRead(String userId) async {
    try {
      final batch = _firestore.batch();
      
      final querySnapshot = await _firestore
          .collection('notifications')
          .where('recipientId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      for (var doc in querySnapshot.docs) {
        batch.update(doc.reference, {
          'isRead': true,
          'readAt': Timestamp.fromDate(DateTime.now()),
        });
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to mark all notifications as read: $e');
    }
  }

  // Delete notification (soft delete)
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .update({'isActive': false});
    } catch (e) {
      throw Exception('Failed to delete notification: $e');
    }
  }

  // Get unread notification count
  Future<int> getUnreadCount(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('notifications')
          .where('recipientId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .where('isActive', isEqualTo: true)
          .get();

      return querySnapshot.docs.length;
    } catch (e) {
      print('Error getting unread count: $e');
      return 0;
    }
  }

  // Build event notification message
  String _buildEventNotificationMessage(EventModel event) {
    final dateStr = _formatEventDate(event);
    final targetInfo = _getTargetAudienceInfo(event.targetAudience);
    
    return '${event.description}\n\n'
           'Date: $dateStr\n'
           'Target: $targetInfo\n\n'
           'Tap to view more details.';
  }

  // Format event date for notification
  String _formatEventDate(EventModel event) {
    if (event.isAllDay) {
      return '${event.startDate.day}/${event.startDate.month}/${event.startDate.year} (All Day)';
    } else {
      return '${event.startDate.day}/${event.startDate.month}/${event.startDate.year} '
             'at ${event.startDate.hour}:${event.startDate.minute.toString().padLeft(2, '0')}';
    }
  }

  // Get target audience info for notification
  String _getTargetAudienceInfo(EventTargetAudience target) {
    if (target.isSchoolWide) {
      return 'All Students';
    } else if (target.grades.isNotEmpty) {
      return 'Grade ${target.grades.join(', ')}';
    } else if (target.specificStudents.isNotEmpty) {
      return 'Specific Students';
    } else {
      return 'All Students';
    }
  }
}