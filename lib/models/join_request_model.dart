import 'package:cloud_firestore/cloud_firestore.dart';

enum RequestType { staff, parent }
enum RequestStatus { pending, approved, rejected }

class JoinRequestModel {
  final String id;
  final String userId;
  final String schoolId;
  final RequestType requestType;
  final RequestStatus status;
  final String userFirstName;
  final String userLastName;
  final String userEmail;
  final String userPhoneNumber;
  final String? message; // Optional message from user
  final String? rejectionReason; // Optional reason for rejection
  final DateTime createdAt;
  final DateTime? respondedAt;
  final String? respondedBy; // Admin user ID who responded

  JoinRequestModel({
    required this.id,
    required this.userId,
    required this.schoolId,
    required this.requestType,
    required this.status,
    required this.userFirstName,
    required this.userLastName,
    required this.userEmail,
    required this.userPhoneNumber,
    this.message,
    this.rejectionReason,
    required this.createdAt,
    this.respondedAt,
    this.respondedBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'schoolId': schoolId,
      'requestType': requestType.name,
      'status': status.name,
      'userFirstName': userFirstName,
      'userLastName': userLastName,
      'userEmail': userEmail,
      'userPhoneNumber': userPhoneNumber,
      'message': message,
      'rejectionReason': rejectionReason,
      'createdAt': Timestamp.fromDate(createdAt),
      'respondedAt': respondedAt != null ? Timestamp.fromDate(respondedAt!) : null,
      'respondedBy': respondedBy,
    };
  }

  factory JoinRequestModel.fromMap(Map<String, dynamic> map) {
    return JoinRequestModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      schoolId: map['schoolId'] ?? '',
      requestType: RequestType.values.firstWhere(
        (e) => e.name == map['requestType'],
        orElse: () => RequestType.staff,
      ),
      status: RequestStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => RequestStatus.pending,
      ),
      userFirstName: map['userFirstName'] ?? '',
      userLastName: map['userLastName'] ?? '',
      userEmail: map['userEmail'] ?? '',
      userPhoneNumber: map['userPhoneNumber'] ?? '',
      message: map['message'],
      rejectionReason: map['rejectionReason'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      respondedAt: map['respondedAt'] != null 
          ? (map['respondedAt'] as Timestamp).toDate() 
          : null,
      respondedBy: map['respondedBy'],
    );
  }

  JoinRequestModel copyWith({
    String? id,
    String? userId,
    String? schoolId,
    RequestType? requestType,
    RequestStatus? status,
    String? userFirstName,
    String? userLastName,
    String? userEmail,
    String? userPhoneNumber,
    String? message,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? respondedAt,
    String? respondedBy,
  }) {
    return JoinRequestModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      schoolId: schoolId ?? this.schoolId,
      requestType: requestType ?? this.requestType,
      status: status ?? this.status,
      userFirstName: userFirstName ?? this.userFirstName,
      userLastName: userLastName ?? this.userLastName,
      userEmail: userEmail ?? this.userEmail,
      userPhoneNumber: userPhoneNumber ?? this.userPhoneNumber,
      message: message ?? this.message,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
      respondedAt: respondedAt ?? this.respondedAt,
      respondedBy: respondedBy ?? this.respondedBy,
    );
  }

  String get fullName => '$userFirstName $userLastName';
  
  bool get isPending => status == RequestStatus.pending;
  bool get isApproved => status == RequestStatus.approved;
  bool get isRejected => status == RequestStatus.rejected;
}