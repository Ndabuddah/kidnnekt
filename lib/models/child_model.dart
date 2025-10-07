import 'package:cloud_firestore/cloud_firestore.dart';

enum ChildGrade {
  preschool,
  kindergarten,
  grade1,
  grade2,
  grade3,
  grade4,
  grade5,
  grade6,
  grade7,
  grade8,
  grade9,
  grade10,
  grade11,
  grade12
}

class ChildModel {
  final String id;
  final String firstName;
  final String lastName;
  final DateTime dateOfBirth;
  final ChildGrade grade;
  final String schoolId;
  final String? gradeId; // Reference to the specific grade model
  final String? classId; // Reference to the specific class model
  final String parentId; // Reference to the guardian/parent user
  final String parentEmail;
  final String? allergies;
  final String? medicalConditions;
  final String? emergencyContact;
  final String? emergencyContactPhone;
  final String? pickupInstructions;
  final List<String> authorizedPickupPersons; // List of person names/IDs
  final DateTime enrollmentDate;
  final DateTime updatedAt;
  final bool isActive;
  final String? profileImageUrl;

  ChildModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    required this.grade,
    required this.schoolId,
    this.gradeId,
    this.classId,
    required this.parentId,
    required this.parentEmail,
    this.allergies,
    this.medicalConditions,
    this.emergencyContact,
    this.emergencyContactPhone,
    this.pickupInstructions,
    this.authorizedPickupPersons = const [],
    required this.enrollmentDate,
    required this.updatedAt,
    this.isActive = true,
    this.profileImageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'dateOfBirth': Timestamp.fromDate(dateOfBirth),
      'grade': grade.toString().split('.').last,
      'schoolId': schoolId,
      'gradeId': gradeId,
      'classId': classId,
      'parentId': parentId,
      'parentEmail': parentEmail,
      'allergies': allergies,
      'medicalConditions': medicalConditions,
      'emergencyContact': emergencyContact,
      'emergencyContactPhone': emergencyContactPhone,
      'pickupInstructions': pickupInstructions,
      'authorizedPickupPersons': authorizedPickupPersons,
      'enrollmentDate': Timestamp.fromDate(enrollmentDate),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
      'profileImageUrl': profileImageUrl,
    };
  }

  factory ChildModel.fromMap(Map<String, dynamic> map) {
    return ChildModel(
      id: map['id'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      dateOfBirth: (map['dateOfBirth'] as Timestamp).toDate(),
      grade: ChildGrade.values.firstWhere(
        (e) => e.toString().split('.').last == map['grade'],
        orElse: () => ChildGrade.kindergarten,
      ),
      schoolId: map['schoolId'] ?? '',
      gradeId: map['gradeId'],
      classId: map['classId'],
      parentId: map['parentId'] ?? '',
      parentEmail: map['parentEmail'] ?? '',
      allergies: map['allergies'],
      medicalConditions: map['medicalConditions'],
      emergencyContact: map['emergencyContact'],
      emergencyContactPhone: map['emergencyContactPhone'],
      pickupInstructions: map['pickupInstructions'],
      authorizedPickupPersons: List<String>.from(map['authorizedPickupPersons'] ?? []),
      enrollmentDate: (map['enrollmentDate'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      isActive: map['isActive'] ?? true,
      profileImageUrl: map['profileImageUrl'],
    );
  }

  String get fullName => '$firstName $lastName';

  int get age {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month || 
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  String get gradeDisplayName {
    switch (grade) {
      case ChildGrade.preschool:
        return 'Preschool';
      case ChildGrade.kindergarten:
        return 'Kindergarten';
      case ChildGrade.grade1:
        return 'Grade 1';
      case ChildGrade.grade2:
        return 'Grade 2';
      case ChildGrade.grade3:
        return 'Grade 3';
      case ChildGrade.grade4:
        return 'Grade 4';
      case ChildGrade.grade5:
        return 'Grade 5';
      case ChildGrade.grade6:
        return 'Grade 6';
      case ChildGrade.grade7:
        return 'Grade 7';
      case ChildGrade.grade8:
        return 'Grade 8';
      case ChildGrade.grade9:
        return 'Grade 9';
      case ChildGrade.grade10:
        return 'Grade 10';
      case ChildGrade.grade11:
        return 'Grade 11';
      case ChildGrade.grade12:
        return 'Grade 12';
    }
  }

  ChildModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    DateTime? dateOfBirth,
    ChildGrade? grade,
    String? schoolId,
    String? parentId,
    String? parentEmail,
    String? allergies,
    String? medicalConditions,
    String? emergencyContact,
    String? emergencyContactPhone,
    String? pickupInstructions,
    List<String>? authorizedPickupPersons,
    DateTime? enrollmentDate,
    DateTime? updatedAt,
    bool? isActive,
    String? profileImageUrl,
  }) {
    return ChildModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      grade: grade ?? this.grade,
      schoolId: schoolId ?? this.schoolId,
      parentId: parentId ?? this.parentId,
      parentEmail: parentEmail ?? this.parentEmail,
      allergies: allergies ?? this.allergies,
      medicalConditions: medicalConditions ?? this.medicalConditions,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
      pickupInstructions: pickupInstructions ?? this.pickupInstructions,
      authorizedPickupPersons: authorizedPickupPersons ?? this.authorizedPickupPersons,
      enrollmentDate: enrollmentDate ?? this.enrollmentDate,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }
}