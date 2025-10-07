import 'package:cloud_firestore/cloud_firestore.dart';

class ClassModel {
  final String id;
  final String schoolId;
  final String gradeId;
  final String className; // e.g., "1A", "1B", "Form 1 East", etc.
  final String? teacherId; // Staff member assigned as class teacher
  final String? teacherName; // Cached teacher name for display
  final int maxStudents; // Maximum number of students allowed
  final int currentStudents; // Current number of enrolled students
  final String? description; // Optional description
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy; // User ID of who created this class

  ClassModel({
    required this.id,
    required this.schoolId,
    required this.gradeId,
    required this.className,
    this.teacherId,
    this.teacherName,
    this.maxStudents = 30,
    this.currentStudents = 0,
    this.description,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'schoolId': schoolId,
      'gradeId': gradeId,
      'className': className,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'maxStudents': maxStudents,
      'currentStudents': currentStudents,
      'description': description,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'createdBy': createdBy,
    };
  }

  factory ClassModel.fromMap(Map<String, dynamic> map) {
    return ClassModel(
      id: map['id'] ?? '',
      schoolId: map['schoolId'] ?? '',
      gradeId: map['gradeId'] ?? '',
      className: map['className'] ?? '',
      teacherId: map['teacherId'],
      teacherName: map['teacherName'],
      maxStudents: map['maxStudents']?.toInt() ?? 30,
      currentStudents: map['currentStudents']?.toInt() ?? 0,
      description: map['description'],
      isActive: map['isActive'] ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdBy: map['createdBy'] ?? '',
    );
  }

  ClassModel copyWith({
    String? id,
    String? schoolId,
    String? gradeId,
    String? className,
    String? teacherId,
    String? teacherName,
    int? maxStudents,
    int? currentStudents,
    String? description,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
  }) {
    return ClassModel(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      gradeId: gradeId ?? this.gradeId,
      className: className ?? this.className,
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      maxStudents: maxStudents ?? this.maxStudents,
      currentStudents: currentStudents ?? this.currentStudents,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  // Helper methods
  bool get hasTeacher => teacherId != null && teacherId!.isNotEmpty;
  bool get isFull => currentStudents >= maxStudents;
  bool get hasAvailableSpots => currentStudents < maxStudents;
  int get availableSpots => maxStudents - currentStudents;
  double get occupancyRate => maxStudents > 0 ? (currentStudents / maxStudents) : 0.0;

  @override
  String toString() {
    return 'ClassModel(id: $id, schoolId: $schoolId, gradeId: $gradeId, className: $className, teacherName: $teacherName, currentStudents: $currentStudents/$maxStudents)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ClassModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Helper class for class naming conventions
class ClassNamingHelper {
  static List<String> getStandardClassSuffixes() {
    return ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J'];
  }

  static List<String> getDirectionalSuffixes() {
    return ['East', 'West', 'North', 'South', 'Central'];
  }

  static List<String> getColorSuffixes() {
    return ['Red', 'Blue', 'Green', 'Yellow', 'Orange', 'Purple', 'Pink', 'Brown'];
  }

  static String generateClassName(String gradeName, String suffix) {
    return '$gradeName $suffix';
  }

  static List<String> generateClassNames(String gradeName, int count, {String type = 'standard'}) {
    List<String> suffixes;
    switch (type) {
      case 'directional':
        suffixes = getDirectionalSuffixes();
        break;
      case 'color':
        suffixes = getColorSuffixes();
        break;
      default:
        suffixes = getStandardClassSuffixes();
    }
    
    return suffixes.take(count).map((suffix) => generateClassName(gradeName, suffix)).toList();
  }
}