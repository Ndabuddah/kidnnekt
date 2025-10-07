import 'package:cloud_firestore/cloud_firestore.dart';

enum AbsenceType { sick, family, medical, vacation, other }
enum AbsenceStatus { pending, approved, rejected }

class AbsenceModel {
  final String id;
  final String childId;
  final String parentId;
  final String schoolId;
  final String? teacherId;
  final DateTime startDate;
  final DateTime endDate;
  final AbsenceType type;
  final String reason;
  final AbsenceStatus status;
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> attachments; // URLs to medical certificates, etc.

  AbsenceModel({
    required this.id,
    required this.childId,
    required this.parentId,
    required this.schoolId,
    this.teacherId,
    required this.startDate,
    required this.endDate,
    required this.type,
    required this.reason,
    this.status = AbsenceStatus.pending,
    this.approvedBy,
    this.approvedAt,
    this.rejectionReason,
    required this.createdAt,
    required this.updatedAt,
    this.attachments = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'childId': childId,
      'parentId': parentId,
      'schoolId': schoolId,
      'teacherId': teacherId,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'type': type.toString().split('.').last,
      'reason': reason,
      'status': status.toString().split('.').last,
      'approvedBy': approvedBy,
      'approvedAt': approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
      'rejectionReason': rejectionReason,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'attachments': attachments,
    };
  }

  factory AbsenceModel.fromMap(Map<String, dynamic> map) {
    return AbsenceModel(
      id: map['id'] ?? '',
      childId: map['childId'] ?? '',
      parentId: map['parentId'] ?? '',
      schoolId: map['schoolId'] ?? '',
      teacherId: map['teacherId'],
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      type: AbsenceType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => AbsenceType.other,
      ),
      reason: map['reason'] ?? '',
      status: AbsenceStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => AbsenceStatus.pending,
      ),
      approvedBy: map['approvedBy'],
      approvedAt: map['approvedAt'] != null 
          ? (map['approvedAt'] as Timestamp).toDate() 
          : null,
      rejectionReason: map['rejectionReason'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      attachments: List<String>.from(map['attachments'] ?? []),
    );
  }

  AbsenceModel copyWith({
    String? id,
    String? childId,
    String? parentId,
    String? schoolId,
    String? teacherId,
    DateTime? startDate,
    DateTime? endDate,
    AbsenceType? type,
    String? reason,
    AbsenceStatus? status,
    String? approvedBy,
    DateTime? approvedAt,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? attachments,
  }) {
    return AbsenceModel(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      parentId: parentId ?? this.parentId,
      schoolId: schoolId ?? this.schoolId,
      teacherId: teacherId ?? this.teacherId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      type: type ?? this.type,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      attachments: attachments ?? this.attachments,
    );
  }

  bool get isActive => status == AbsenceStatus.approved;
  bool get isPending => status == AbsenceStatus.pending;
  bool get isRejected => status == AbsenceStatus.rejected;
  
  int get durationInDays {
    return endDate.difference(startDate).inDays + 1;
  }
}