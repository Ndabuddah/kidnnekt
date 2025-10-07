import 'package:cloud_firestore/cloud_firestore.dart';
import 'staff_request_model.dart';

class StaffModel {
  final String id;
  final String userId; // Reference to UserModel
  final String schoolId; // Reference to SchoolModel
  final StaffRole role;
  final String qualifications;
  final String experience;
  final DateTime joinedDate;
  final DateTime updatedAt;
  final bool isActive;
  final List<String> permissions; // Specific permissions within the school

  StaffModel({
    required this.id,
    required this.userId,
    required this.schoolId,
    required this.role,
    required this.qualifications,
    required this.experience,
    required this.joinedDate,
    required this.updatedAt,
    this.isActive = true,
    this.permissions = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'schoolId': schoolId,
      'role': role.toString().split('.').last,
      'qualifications': qualifications,
      'experience': experience,
      'joinedDate': Timestamp.fromDate(joinedDate),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
      'permissions': permissions,
    };
  }

  factory StaffModel.fromMap(Map<String, dynamic> map) {
    return StaffModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      schoolId: map['schoolId'] ?? '',
      role: StaffRole.values.firstWhere(
        (e) => e.toString().split('.').last == map['role'],
        orElse: () => StaffRole.teacher,
      ),
      qualifications: map['qualifications'] ?? '',
      experience: map['experience'] ?? '',
      joinedDate: (map['joinedDate'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      isActive: map['isActive'] ?? true,
      permissions: List<String>.from(map['permissions'] ?? []),
    );
  }

  StaffModel copyWith({
    String? id,
    String? userId,
    String? schoolId,
    StaffRole? role,
    String? qualifications,
    String? experience,
    DateTime? joinedDate,
    DateTime? updatedAt,
    bool? isActive,
    List<String>? permissions,
  }) {
    return StaffModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      schoolId: schoolId ?? this.schoolId,
      role: role ?? this.role,
      qualifications: qualifications ?? this.qualifications,
      experience: experience ?? this.experience,
      joinedDate: joinedDate ?? this.joinedDate,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      permissions: permissions ?? this.permissions,
    );
  }
}