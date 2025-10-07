import 'package:cloud_firestore/cloud_firestore.dart';

enum EventType { academic, sports, cultural, meeting, holiday, detention, reminder, achievement }

class EventTargetAudience {
  final List<String> grades; // Empty array means all grades
  final List<String> classrooms; // Specific classrooms
  final List<String> specificStudents; // Specific student IDs
  final bool isSchoolWide;

  EventTargetAudience({
    this.grades = const [],
    this.classrooms = const [],
    this.specificStudents = const [],
    this.isSchoolWide = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'grades': grades,
      'classrooms': classrooms,
      'specificStudents': specificStudents,
      'isSchoolWide': isSchoolWide,
    };
  }

  factory EventTargetAudience.fromMap(Map<String, dynamic> map) {
    return EventTargetAudience(
      grades: List<String>.from(map['grades'] ?? []),
      classrooms: List<String>.from(map['classrooms'] ?? []),
      specificStudents: List<String>.from(map['specificStudents'] ?? []),
      isSchoolWide: map['isSchoolWide'] ?? false,
    );
  }
}

class EventAttachment {
  final String name;
  final String url;
  final String type; // "image", "document", "video"

  EventAttachment({
    required this.name,
    required this.url,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'url': url,
      'type': type,
    };
  }

  factory EventAttachment.fromMap(Map<String, dynamic> map) {
    return EventAttachment(
      name: map['name'] ?? '',
      url: map['url'] ?? '',
      type: map['type'] ?? '',
    );
  }
}

enum EventAttendanceStatus { pending, confirmed, declined, noResponse }

class EventModification {
  final String id;
  final String modifiedBy;
  final DateTime modifiedAt;
  final String field;
  final dynamic oldValue;
  final dynamic newValue;
  final String? reason;

  EventModification({
    required this.id,
    required this.modifiedBy,
    required this.modifiedAt,
    required this.field,
    required this.oldValue,
    required this.newValue,
    this.reason,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'modifiedBy': modifiedBy,
      'modifiedAt': Timestamp.fromDate(modifiedAt),
      'field': field,
      'oldValue': oldValue,
      'newValue': newValue,
      'reason': reason,
    };
  }

  factory EventModification.fromMap(Map<String, dynamic> map) {
    return EventModification(
      id: map['id'] ?? '',
      modifiedBy: map['modifiedBy'] ?? '',
      modifiedAt: (map['modifiedAt'] as Timestamp).toDate(),
      field: map['field'] ?? '',
      oldValue: map['oldValue'],
      newValue: map['newValue'],
      reason: map['reason'],
    );
  }
}

class EventModel {
  final String id;
  final String schoolId;
  final String createdBy; // Staff user ID
  final String title;
  final String description;
  final EventType type;
  final DateTime startDate;
  final DateTime endDate;
  final bool isAllDay;
  final EventTargetAudience targetAudience;
  final bool requiresRSVP;
  final int? maxParticipants;
  final List<EventAttachment> attachments;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final bool requiresAttendanceConfirmation;
  final Map<String, EventAttendanceStatus> attendanceResponses; // childId -> status
  final List<EventModification> modifications;

  EventModel({
    required this.id,
    required this.schoolId,
    required this.createdBy,
    required this.title,
    required this.description,
    required this.type,
    required this.startDate,
    required this.endDate,
    this.isAllDay = false,
    required this.targetAudience,
    this.requiresRSVP = false,
    this.maxParticipants,
    this.attachments = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.requiresAttendanceConfirmation = false,
    this.attendanceResponses = const {},
    this.modifications = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'schoolId': schoolId,
      'createdBy': createdBy,
      'title': title,
      'description': description,
      'type': type.toString().split('.').last,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'isAllDay': isAllDay,
      'targetAudience': targetAudience.toMap(),
      'requiresRSVP': requiresRSVP,
      'maxParticipants': maxParticipants,
      'attachments': attachments.map((a) => a.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
      'requiresAttendanceConfirmation': requiresAttendanceConfirmation,
      'attendanceResponses': attendanceResponses.map((key, value) => 
          MapEntry(key, value.toString().split('.').last)),
      'modifications': modifications.map((x) => x.toMap()).toList(),
    };
  }

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id'] ?? '',
      schoolId: map['schoolId'] ?? '',
      createdBy: map['createdBy'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      type: EventType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => EventType.academic,
      ),
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      isAllDay: map['isAllDay'] ?? false,
      targetAudience: EventTargetAudience.fromMap(map['targetAudience'] ?? {}),
      requiresRSVP: map['requiresRSVP'] ?? false,
      maxParticipants: map['maxParticipants'],
      attachments: (map['attachments'] as List<dynamic>?)
          ?.map((a) => EventAttachment.fromMap(a))
          .toList() ?? [],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      isActive: map['isActive'] ?? true,
      requiresAttendanceConfirmation: map['requiresAttendanceConfirmation'] ?? false,
      attendanceResponses: Map<String, EventAttendanceStatus>.from(
        map['attendanceResponses']?.map((key, value) => MapEntry(
          key,
          EventAttendanceStatus.values.firstWhere(
            (e) => e.toString().split('.').last == value,
            orElse: () => EventAttendanceStatus.noResponse,
          ),
        )) ?? {},
      ),
      modifications: List<EventModification>.from(
        map['modifications']?.map((x) => EventModification.fromMap(x)) ?? [],
      ),
    );
  }

  EventModel copyWith({
    String? id,
    String? schoolId,
    String? createdBy,
    String? title,
    String? description,
    EventType? type,
    DateTime? startDate,
    DateTime? endDate,
    bool? isAllDay,
    EventTargetAudience? targetAudience,
    bool? requiresRSVP,
    int? maxParticipants,
    List<EventAttachment>? attachments,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return EventModel(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      createdBy: createdBy ?? this.createdBy,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isAllDay: isAllDay ?? this.isAllDay,
      targetAudience: targetAudience ?? this.targetAudience,
      requiresRSVP: requiresRSVP ?? this.requiresRSVP,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }
}