import 'package:cloud_firestore/cloud_firestore.dart';

enum SchoolType { primary, secondary, combined }

class GradeModel {
  final String id;
  final String schoolId;
  final String gradeName; // e.g., "Grade 1", "Grade 2", "Form 1", etc.
  final int gradeLevel; // 1, 2, 3, etc. for sorting
  final SchoolType schoolType;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy; // User ID of who created this grade

  GradeModel({
    required this.id,
    required this.schoolId,
    required this.gradeName,
    required this.gradeLevel,
    required this.schoolType,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'schoolId': schoolId,
      'gradeName': gradeName,
      'gradeLevel': gradeLevel,
      'schoolType': schoolType.name,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'createdBy': createdBy,
    };
  }

  factory GradeModel.fromMap(Map<String, dynamic> map) {
    return GradeModel(
      id: map['id'] ?? '',
      schoolId: map['schoolId'] ?? '',
      gradeName: map['gradeName'] ?? '',
      gradeLevel: map['gradeLevel']?.toInt() ?? 0,
      schoolType: SchoolType.values.firstWhere(
        (e) => e.name == map['schoolType'],
        orElse: () => SchoolType.primary,
      ),
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdBy: map['createdBy'] ?? '',
    );
  }

  GradeModel copyWith({
    String? id,
    String? schoolId,
    String? gradeName,
    int? gradeLevel,
    SchoolType? schoolType,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
  }) {
    return GradeModel(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      gradeName: gradeName ?? this.gradeName,
      gradeLevel: gradeLevel ?? this.gradeLevel,
      schoolType: schoolType ?? this.schoolType,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  @override
  String toString() {
    return 'GradeModel(id: $id, schoolId: $schoolId, gradeName: $gradeName, gradeLevel: $gradeLevel, schoolType: $schoolType, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GradeModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Helper class for predefined grade structures
class GradeStructure {
  static List<Map<String, dynamic>> getPrimaryGrades() {
    return [
      {'name': 'Grade 1', 'level': 1},
      {'name': 'Grade 2', 'level': 2},
      {'name': 'Grade 3', 'level': 3},
      {'name': 'Grade 4', 'level': 4},
      {'name': 'Grade 5', 'level': 5},
      {'name': 'Grade 6', 'level': 6},
      {'name': 'Grade 7', 'level': 7},
    ];
  }

  static List<Map<String, dynamic>> getSecondaryGrades() {
    return [
      {'name': 'Form 1', 'level': 8},
      {'name': 'Form 2', 'level': 9},
      {'name': 'Form 3', 'level': 10},
      {'name': 'Form 4', 'level': 11},
      {'name': 'Form 5', 'level': 12},
      {'name': 'Form 6', 'level': 13},
    ];
  }

  static List<Map<String, dynamic>> getCombinedGrades() {
    return [...getPrimaryGrades(), ...getSecondaryGrades()];
  }
}