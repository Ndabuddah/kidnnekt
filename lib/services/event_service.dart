import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';
import '../models/child_model.dart';
import '../models/user_model.dart';
import 'notification_service.dart';

class EventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  // Create a new event
  Future<String> createEvent(EventModel event) async {
    try {
      final eventRef = _firestore.collection('events').doc();
      final eventWithId = event.copyWith(id: eventRef.id);
      
      await eventRef.set(eventWithId.toMap());
      
      // Trigger notifications to relevant parents
      await _sendEventNotifications(eventWithId);
      
      return eventRef.id;
    } catch (e) {
      throw Exception('Failed to create event: $e');
    }
  }

  // Get events for a school
  Future<List<EventModel>> getSchoolEvents({
    required String schoolId,
    DateTime? startDate,
    DateTime? endDate,
    List<EventType>? eventTypes,
  }) async {
    try {
      Query query = _firestore
          .collection('events')
          .where('schoolId', isEqualTo: schoolId)
          .where('isActive', isEqualTo: true);

      if (startDate != null) {
        query = query.where('startDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
      }

      if (endDate != null) {
        query = query.where('endDate', isLessThanOrEqualTo: Timestamp.fromDate(endDate));
      }

      final querySnapshot = await query.get();
      
      List<EventModel> events = querySnapshot.docs
          .map((doc) => EventModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      // Filter by event types if specified
      if (eventTypes != null && eventTypes.isNotEmpty) {
        events = events.where((event) => eventTypes.contains(event.type)).toList();
      }

      return events;
    } catch (e) {
      throw Exception('Failed to get school events: $e');
    }
  }

  // Get events for a specific user (parent/student)
  Future<List<EventModel>> getUserEvents({
    required String schoolId,
    required String userId,
    String? childId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      // Get all school events first
      List<EventModel> allEvents = await getSchoolEvents(
        schoolId: schoolId,
        startDate: startDate,
        endDate: endDate,
      );

      // If childId is provided, get the child's grade
      String? childGrade;
      if (childId != null) {
        final childDoc = await _firestore.collection('children').doc(childId).get();
        if (childDoc.exists) {
          final child = ChildModel.fromMap(childDoc.data()!);
          childGrade = child.grade.toString().split('.').last;
        }
      }

      // Filter events based on target audience
      List<EventModel> relevantEvents = allEvents.where((event) {
        final target = event.targetAudience;
        
        // School-wide events
        if (target.isSchoolWide) return true;
        
        // Grade-specific events
        if (childGrade != null && target.grades.contains(childGrade)) return true;
        
        // Student-specific events
        if (childId != null && target.specificStudents.contains(childId)) return true;
        
        // If no specific targeting, include all events
        if (target.grades.isEmpty && target.specificStudents.isEmpty && !target.isSchoolWide) {
          return true;
        }
        
        return false;
      }).toList();

      return relevantEvents;
    } catch (e) {
      throw Exception('Failed to get user events: $e');
    }
  }

  // Update an event
  Future<void> updateEvent(EventModel event) async {
    try {
      await _firestore
          .collection('events')
          .doc(event.id)
          .update(event.copyWith(updatedAt: DateTime.now()).toMap());
    } catch (e) {
      throw Exception('Failed to update event: $e');
    }
  }

  // Delete an event (soft delete)
  Future<void> deleteEvent(String eventId) async {
    try {
      await _firestore
          .collection('events')
          .doc(eventId)
          .update({
        'isActive': false,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to delete event: $e');
    }
  }

  // Send notifications to relevant parents when an event is created
  Future<void> _sendEventNotifications(EventModel event) async {
    try {
      final target = event.targetAudience;
      Set<String> parentIds = {};

      // School-wide events - notify all parents
      if (target.isSchoolWide) {
        parentIds.addAll(await _getAllParentIds(event.schoolId));
      } else {
        // Grade-specific events
        if (target.grades.isNotEmpty) {
          for (String grade in target.grades) {
            parentIds.addAll(await _getParentIdsByGrade(event.schoolId, grade));
          }
        }

        // Student-specific events
        if (target.specificStudents.isNotEmpty) {
          for (String studentId in target.specificStudents) {
            parentIds.addAll(await _getParentIdsByStudent(studentId));
          }
        }

        // If no specific targeting, notify all parents
        if (target.grades.isEmpty && target.specificStudents.isEmpty) {
          parentIds.addAll(await _getAllParentIds(event.schoolId));
        }
      }

      // Send notifications to all relevant parents
      for (String parentId in parentIds) {
        await _notificationService.createEventNotification(
          parentId: parentId,
          event: event,
        );
      }
    } catch (e) {
      print('Error sending event notifications: $e');
    }
  }

  // Get all parent IDs for a school
  Future<Set<String>> _getAllParentIds(String schoolId) async {
    try {
      final childrenSnapshot = await _firestore
          .collection('children')
          .where('schoolId', isEqualTo: schoolId)
          .get();

      Set<String> parentIds = {};
      for (var doc in childrenSnapshot.docs) {
        final child = ChildModel.fromMap(doc.data());
        parentIds.add(child.parentId);
      }

      return parentIds;
    } catch (e) {
      print('Error getting all parent IDs: $e');
      return {};
    }
  }

  // Get parent IDs for a specific grade
  Future<Set<String>> _getParentIdsByGrade(String schoolId, String grade) async {
    try {
      final childrenSnapshot = await _firestore
          .collection('children')
          .where('schoolId', isEqualTo: schoolId)
          .where('grade', isEqualTo: grade)
          .get();

      Set<String> parentIds = {};
      for (var doc in childrenSnapshot.docs) {
        final child = ChildModel.fromMap(doc.data());
        parentIds.add(child.parentId);
      }

      return parentIds;
    } catch (e) {
      print('Error getting parent IDs by grade: $e');
      return {};
    }
  }

  // Get parent IDs for a specific student
  Future<Set<String>> _getParentIdsByStudent(String studentId) async {
    try {
      final childDoc = await _firestore.collection('children').doc(studentId).get();
      
      if (childDoc.exists) {
        final child = ChildModel.fromMap(childDoc.data()!);
        return {child.parentId};
      }

      return {};
    } catch (e) {
      print('Error getting parent IDs by student: $e');
      return {};
    }
  }

  // Update event attendance response
  Future<void> updateEventAttendance({
    required String eventId,
    required String childId,
    required EventAttendanceStatus status,
  }) async {
    try {
      await _firestore.collection('events').doc(eventId).update({
        'attendanceResponses.$childId': status.toString().split('.').last,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to update event attendance: $e');
    }
  }

  // Get attendance summary for an event
  Future<Map<String, int>> getEventAttendanceSummary(String eventId) async {
    try {
      final eventDoc = await _firestore.collection('events').doc(eventId).get();
      final event = EventModel.fromMap(eventDoc.data()!);
      
      final summary = <String, int>{
        'confirmed': 0,
        'declined': 0,
        'pending': 0,
        'noResponse': 0,
      };

      for (final status in event.attendanceResponses.values) {
        switch (status) {
          case EventAttendanceStatus.confirmed:
            summary['confirmed'] = (summary['confirmed'] ?? 0) + 1;
            break;
          case EventAttendanceStatus.declined:
            summary['declined'] = (summary['declined'] ?? 0) + 1;
            break;
          case EventAttendanceStatus.pending:
            summary['pending'] = (summary['pending'] ?? 0) + 1;
            break;
          case EventAttendanceStatus.noResponse:
            summary['noResponse'] = (summary['noResponse'] ?? 0) + 1;
            break;
        }
      }

      return summary;
    } catch (e) {
      throw Exception('Failed to get attendance summary: $e');
    }
  }

  // Modify an existing event
  Future<void> modifyEvent({
    required String eventId,
    required String modifiedBy,
    String? title,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    EventTargetAudience? targetAudience,
    String? reason,
  }) async {
    try {
      // Get current event
      final eventDoc = await _firestore.collection('events').doc(eventId).get();
      final currentEvent = EventModel.fromMap(eventDoc.data()!);

      final modifications = <EventModification>[];
      final updateData = <String, dynamic>{
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      };

      // Track modifications
      if (title != null && title != currentEvent.title) {
        modifications.add(EventModification(
          id: _firestore.collection('events').doc().id,
          modifiedBy: modifiedBy,
          modifiedAt: DateTime.now(),
          field: 'title',
          oldValue: currentEvent.title,
          newValue: title,
          reason: reason,
        ));
        updateData['title'] = title;
      }

      if (description != null && description != currentEvent.description) {
        modifications.add(EventModification(
          id: _firestore.collection('events').doc().id,
          modifiedBy: modifiedBy,
          modifiedAt: DateTime.now(),
          field: 'description',
          oldValue: currentEvent.description,
          newValue: description,
          reason: reason,
        ));
        updateData['description'] = description;
      }

      if (startDate != null && startDate != currentEvent.startDate) {
        modifications.add(EventModification(
          id: _firestore.collection('events').doc().id,
          modifiedBy: modifiedBy,
          modifiedAt: DateTime.now(),
          field: 'startDate',
          oldValue: currentEvent.startDate.toIso8601String(),
          newValue: startDate.toIso8601String(),
          reason: reason,
        ));
        updateData['startDate'] = Timestamp.fromDate(startDate);
      }

      if (endDate != null && endDate != currentEvent.endDate) {
        modifications.add(EventModification(
          id: _firestore.collection('events').doc().id,
          modifiedBy: modifiedBy,
          modifiedAt: DateTime.now(),
          field: 'endDate',
          oldValue: currentEvent.endDate.toIso8601String(),
          newValue: endDate.toIso8601String(),
          reason: reason,
        ));
        updateData['endDate'] = Timestamp.fromDate(endDate);
      }

      if (targetAudience != null) {
        modifications.add(EventModification(
          id: _firestore.collection('events').doc().id,
          modifiedBy: modifiedBy,
          modifiedAt: DateTime.now(),
          field: 'targetAudience',
          oldValue: currentEvent.targetAudience.toMap(),
          newValue: targetAudience.toMap(),
          reason: reason,
        ));
        updateData['targetAudience'] = targetAudience.toMap();
      }

      // Add modifications to the event
      if (modifications.isNotEmpty) {
        final allModifications = [...currentEvent.modifications, ...modifications];
        updateData['modifications'] = allModifications.map((m) => m.toMap()).toList();

        await _firestore.collection('events').doc(eventId).update(updateData);

        // Notify affected parents about the changes
        await _notifyEventModification(currentEvent, modifications);
      }
    } catch (e) {
      throw Exception('Failed to modify event: $e');
    }
  }

  // Cancel an event
  Future<void> cancelEvent({
    required String eventId,
    required String cancelledBy,
    required String reason,
  }) async {
    try {
      await _firestore.collection('events').doc(eventId).update({
        'isActive': false,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      // Add cancellation as a modification
      final modification = EventModification(
        id: _firestore.collection('events').doc().id,
        modifiedBy: cancelledBy,
        modifiedAt: DateTime.now(),
        field: 'status',
        oldValue: 'active',
        newValue: 'cancelled',
        reason: reason,
      );

      await _firestore.collection('events').doc(eventId).update({
        'modifications': FieldValue.arrayUnion([modification.toMap()]),
      });

      // Notify parents about cancellation
      final eventDoc = await _firestore.collection('events').doc(eventId).get();
      final event = EventModel.fromMap(eventDoc.data()!);
      await _notifyEventCancellation(event, reason);
    } catch (e) {
      throw Exception('Failed to cancel event: $e');
    }
  }

  // Private method to notify about event modifications
  Future<void> _notifyEventModification(EventModel event, List<EventModification> modifications) async {
    try {
      final targetParents = await _getTargetParents(event.targetAudience, event.schoolId);
      
      String changesText = modifications.map((m) {
        switch (m.field) {
          case 'title':
            return 'Title changed to "${m.newValue}"';
          case 'description':
            return 'Description updated';
          case 'startDate':
            return 'Start date changed to ${_formatDate(DateTime.parse(m.newValue))}';
          case 'endDate':
            return 'End date changed to ${_formatDate(DateTime.parse(m.newValue))}';
          case 'targetAudience':
            return 'Target audience updated';
          default:
            return '${m.field} updated';
        }
      }).join(', ');

      for (final parentId in targetParents) {
        await _notificationService.createEventNotification(
          parentId: parentId,
          event: event.copyWith(
            title: 'Event Modified: ${event.title}',
            description: 'The following changes have been made: $changesText',
          ),
        );
      }
    } catch (e) {
      print('Error notifying event modification: $e');
    }
  }

  // Private method to notify about event cancellation
  Future<void> _notifyEventCancellation(EventModel event, String reason) async {
    try {
      final targetParents = await _getTargetParents(event.targetAudience, event.schoolId);
      
      for (final parentId in targetParents) {
        await _notificationService.createEventNotification(
          parentId: parentId,
          event: event.copyWith(
            title: 'Event Cancelled: ${event.title}',
            description: 'This event has been cancelled. Reason: $reason',
          ),
        );
      }
    } catch (e) {
      print('Error notifying event cancellation: $e');
    }
  }

  // Helper method to get target parents
  Future<Set<String>> _getTargetParents(EventTargetAudience targetAudience, String schoolId) async {
    Set<String> parentIds = {};

    if (targetAudience.isSchoolWide) {
      parentIds.addAll(await _getAllParentIds(schoolId));
    } else {
      if (targetAudience.grades.isNotEmpty) {
        for (String grade in targetAudience.grades) {
          parentIds.addAll(await _getParentIdsByGrade(schoolId, grade));
        }
      }

      if (targetAudience.specificStudents.isNotEmpty) {
        for (String studentId in targetAudience.specificStudents) {
          parentIds.addAll(await _getParentIdsByStudent(studentId));
        }
      }

      if (targetAudience.grades.isEmpty && targetAudience.specificStudents.isEmpty) {
        parentIds.addAll(await _getAllParentIds(schoolId));
      }
    }

    return parentIds;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}