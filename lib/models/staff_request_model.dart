import 'package:cloud_firestore/cloud_firestore.dart';

enum StaffRequestStatus { pending, approved, rejected }

enum StaffRole { teacher, coach, administrator, counselor }

class StaffRequestModel {
  final String id;
  final String staffUserId;
  final String schoolId;
  final String staffEmail;
  final String staffFirstName;
  final String staffLastName;
  final StaffRole staffRole;
  final String qualifications;
  final String experience;
  final String message; // Optional message from staff to school
  final StaffRequestStatus status;
  final DateTime requestDate;
  final DateTime? responseDate;
  final String? responseMessage; // Optional message from school
  final String? reviewedBy; // School admin who reviewed the request

  StaffRequestModel({
    required this.id,
    required this.staffUserId,
    required this.schoolId,
    required this.staffEmail,
    required this.staffFirstName,
    required this.staffLastName,
    required this.staffRole,
    required this.qualifications,
    required this.experience,
    this.message = '',
    this.status = StaffRequestStatus.pending,
    required this.requestDate,
    this.responseDate,
    this.responseMessage,
    this.reviewedBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'staffUserId': staffUserId,
      'schoolId': schoolId,
      'staffEmail': staffEmail,
      'staffFirstName': staffFirstName,
      'staffLastName': staffLastName,
      'staffRole': staffRole.toString().split('.').last,
      'qualifications': qualifications,
      'experience': experience,
      'message': message,
      'status': status.toString().split('.').last,
      'requestDate': Timestamp.fromDate(requestDate),
      'responseDate': responseDate != null ? Timestamp.fromDate(responseDate!) : null,
      'responseMessage': responseMessage,
      'reviewedBy': reviewedBy,
    };
  }

  factory StaffRequestModel.fromMap(Map<String, dynamic> map) {
    return StaffRequestModel(
      id: map['id'] ?? '',
      staffUserId: map['staffUserId'] ?? '',
      schoolId: map['schoolId'] ?? '',
      staffEmail: map['staffEmail'] ?? '',
      staffFirstName: map['staffFirstName'] ?? '',
      staffLastName: map['staffLastName'] ?? '',
      staffRole: StaffRole.values.firstWhere(
        (e) => e.toString().split('.').last == map['staffRole'],
        orElse: () => StaffRole.teacher,
      ),
      qualifications: map['qualifications'] ?? '',
      experience: map['experience'] ?? '',
      message: map['message'] ?? '',
      status: StaffRequestStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => StaffRequestStatus.pending,
      ),
      requestDate: (map['requestDate'] as Timestamp).toDate(),
      responseDate: map['responseDate'] != null 
          ? (map['responseDate'] as Timestamp).toDate() 
          : null,
      responseMessage: map['responseMessage'],
      reviewedBy: map['reviewedBy'],
    );
  }

  String get staffFullName => '$staffFirstName $staffLastName';

  StaffRequestModel copyWith({
    String? id,
    String? staffUserId,
    String? schoolId,
    String? staffEmail,
    String? staffFirstName,
    String? staffLastName,
    StaffRole? staffRole,
    String? qualifications,
    String? experience,
    String? message,
    StaffRequestStatus? status,
    DateTime? requestDate,
    DateTime? responseDate,
    String? responseMessage,
    String? reviewedBy,
  }) {
    return StaffRequestModel(
      id: id ?? this.id,
      staffUserId: staffUserId ?? this.staffUserId,
      schoolId: schoolId ?? this.schoolId,
      staffEmail: staffEmail ?? this.staffEmail,
      staffFirstName: staffFirstName ?? this.staffFirstName,
      staffLastName: staffLastName ?? this.staffLastName,
      staffRole: staffRole ?? this.staffRole,
      qualifications: qualifications ?? this.qualifications,
      experience: experience ?? this.experience,
      message: message ?? this.message,
      status: status ?? this.status,
      requestDate: requestDate ?? this.requestDate,
      responseDate: responseDate ?? this.responseDate,
      responseMessage: responseMessage ?? this.responseMessage,
      reviewedBy: reviewedBy ?? this.reviewedBy,
    );
  }
}