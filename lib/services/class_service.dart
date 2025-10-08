import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/class_model.dart';
import '../models/grade_model.dart';

class ClassService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Create a new class
  Future<String> createClass(ClassModel classModel) async {
    try {
      final docRef = await _firestore
          .collection('schools')
          .doc(classModel.schoolId)
          .collection('classes')
          .add(classModel.toMap());
      
      // Update the class with the generated ID
      await docRef.update({'id': docRef.id});
      
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create class: $e');
    }
  }
  
  // Get all classes for a school
  Future<List<ClassModel>> getClassesBySchool(String schoolId) async {
    try {
      final querySnapshot = await _firestore
          .collection('schools')
          .doc(schoolId)
          .collection('classes')
          .orderBy('className')
          .get();
      
      return querySnapshot.docs
          .map((doc) => ClassModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch classes: $e');
    }
  }
  
  // Get classes by grade
  Future<List<ClassModel>> getClassesByGrade(String schoolId, String gradeId) async {
    try {
      final querySnapshot = await _firestore
          .collection('schools')
          .doc(schoolId)
          .collection('classes')
          .where('gradeId', isEqualTo: gradeId)
          .orderBy('className')
          .get();
      
      return querySnapshot.docs
          .map((doc) => ClassModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch classes by grade: $e');
    }
  }
  
  // Get classes by teacher
  Future<List<ClassModel>> getClassesByTeacher(String schoolId, String teacherId) async {
    try {
      final querySnapshot = await _firestore
          .collection('schools')
          .doc(schoolId)
          .collection('classes')
          .where('teacherId', isEqualTo: teacherId)
          .orderBy('className')
          .get();
      
      return querySnapshot.docs
          .map((doc) => ClassModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch classes by teacher: $e');
    }
  }
  
  // Update a class
  Future<void> updateClass(ClassModel classModel) async {
    try {
      await _firestore
          .collection('schools')
          .doc(classModel.schoolId)
          .collection('classes')
          .doc(classModel.id)
          .update(classModel.toMap());
    } catch (e) {
      throw Exception('Failed to update class: $e');
    }
  }
  
  // Delete a class
  Future<void> deleteClass(String schoolId, String classId) async {
    try {
      // TODO: Check if there are any students enrolled in this class
      // This would require checking the students collection when implemented
      
      await _firestore
          .collection('schools')
          .doc(schoolId)
          .collection('classes')
          .doc(classId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete class: $e');
    }
  }
  
  // Get a specific class
  Future<ClassModel?> getClass(String schoolId, String classId) async {
    try {
      final doc = await _firestore
          .collection('schools')
          .doc(schoolId)
          .collection('classes')
          .doc(classId)
          .get();
      
      if (doc.exists) {
        return ClassModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch class: $e');
    }
  }
  
  // Assign teacher to class
  Future<void> assignTeacher(String schoolId, String classId, String teacherId) async {
    try {
      await _firestore
          .collection('schools')
          .doc(schoolId)
          .collection('classes')
          .doc(classId)
          .update({
            'teacherId': teacherId,
            'updatedAt': Timestamp.fromDate(DateTime.now()),
          });
    } catch (e) {
      throw Exception('Failed to assign teacher: $e');
    }
  }
  
  // Remove teacher from class
  Future<void> removeTeacher(String schoolId, String classId) async {
    try {
      await _firestore
          .collection('schools')
          .doc(schoolId)
          .collection('classes')
          .doc(classId)
          .update({
            'teacherId': null,
            'updatedAt': Timestamp.fromDate(DateTime.now()),
          });
    } catch (e) {
      throw Exception('Failed to remove teacher: $e');
    }
  }
  
  // Update student count
  Future<void> updateStudentCount(String schoolId, String classId, int newCount) async {
    try {
      await _firestore
          .collection('schools')
          .doc(schoolId)
          .collection('classes')
          .doc(classId)
          .update({
            'currentStudents': newCount,
            'updatedAt': Timestamp.fromDate(DateTime.now()),
          });
    } catch (e) {
      throw Exception('Failed to update student count: $e');
    }
  }
  
  // Check if class has capacity for more students
  Future<bool> hasCapacity(String schoolId, String classId) async {
    try {
      final classModel = await getClass(schoolId, classId);
      if (classModel == null) return false;
      
      return classModel.currentStudents < classModel.maxStudents;
    } catch (e) {
      throw Exception('Failed to check class capacity: $e');
    }
  }
  
  // Get available classes (with capacity) for a grade
  Future<List<ClassModel>> getAvailableClassesByGrade(String schoolId, String gradeId) async {
    try {
      final allClasses = await getClassesByGrade(schoolId, gradeId);
      return allClasses.where((classModel) => 
          classModel.currentStudents < classModel.maxStudents).toList();
    } catch (e) {
      throw Exception('Failed to fetch available classes: $e');
    }
  }
  
  // Stream classes for real-time updates
  Stream<List<ClassModel>> streamClassesBySchool(String schoolId) {
    return _firestore
        .collection('schools')
        .doc(schoolId)
        .collection('classes')
        .orderBy('className')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ClassModel.fromMap(doc.data()))
            .toList());
  }
  
  // Stream classes by grade for real-time updates
  Stream<List<ClassModel>> streamClassesByGrade(String schoolId, String gradeId) {
    return _firestore
        .collection('schools')
        .doc(schoolId)
        .collection('classes')
        .where('gradeId', isEqualTo: gradeId)
        .orderBy('className')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ClassModel.fromMap(doc.data()))
            .toList());
  }
  
  // Generate suggested class names for a grade
  Future<List<String>> generateClassNames(String schoolId, String gradeId, int count) async {
    try {
      final existingClasses = await getClassesByGrade(schoolId, gradeId);
      final existingNames = existingClasses.map((c) => c.className).toSet();
      
      final suggestions = <String>[];
      
      // Try standard alphabetical naming first
      final alphabeticalSuffixes = ClassNamingHelper.getStandardClassSuffixes();
      for (final suffix in alphabeticalSuffixes) {
        if (suggestions.length >= count) break;
        if (!existingNames.contains(suffix)) {
          suggestions.add(suffix);
        }
      }
      
      // If we need more names, use numerical naming
      if (suggestions.length < count) {
        for (int i = 1; i <= 20 && suggestions.length < count; i++) {
          final name = i.toString();
          if (!existingNames.contains(name)) {
            suggestions.add(name);
          }
        }
      }
      
      return suggestions;
    } catch (e) {
      throw Exception('Failed to generate class names: $e');
    }
  }
}