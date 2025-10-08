import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/grade_model.dart';

class GradeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Create a new grade
  Future<String> createGrade(GradeModel grade) async {
    try {
      final docRef = await _firestore
          .collection('schools')
          .doc(grade.schoolId)
          .collection('grades')
          .add(grade.toMap());
      
      // Update the grade with the generated ID
      await docRef.update({'id': docRef.id});
      
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create grade: $e');
    }
  }
  
  // Get all grades for a school
  Future<List<GradeModel>> getGradesBySchool(String schoolId) async {
    try {
      final querySnapshot = await _firestore
          .collection('schools')
          .doc(schoolId)
          .collection('grades')
          .orderBy('gradeLevel')
          .get();
      
      return querySnapshot.docs
          .map((doc) => GradeModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch grades: $e');
    }
  }
  
  // Get grades by school type
  Future<List<GradeModel>> getGradesBySchoolType(String schoolId, SchoolType schoolType) async {
    try {
      final querySnapshot = await _firestore
          .collection('schools')
          .doc(schoolId)
          .collection('grades')
          .where('schoolType', isEqualTo: schoolType.name)
          .orderBy('gradeLevel')
          .get();
      
      return querySnapshot.docs
          .map((doc) => GradeModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch grades by type: $e');
    }
  }
  
  // Update a grade
  Future<void> updateGrade(GradeModel grade) async {
    try {
      await _firestore
          .collection('schools')
          .doc(grade.schoolId)
          .collection('grades')
          .doc(grade.id)
          .update(grade.toMap());
    } catch (e) {
      throw Exception('Failed to update grade: $e');
    }
  }
  
  // Delete a grade
  Future<void> deleteGrade(String schoolId, String gradeId) async {
    try {
      // First, check if there are any classes in this grade
      final classesSnapshot = await _firestore
          .collection('schools')
          .doc(schoolId)
          .collection('classes')
          .where('gradeId', isEqualTo: gradeId)
          .get();
      
      if (classesSnapshot.docs.isNotEmpty) {
        throw Exception('Cannot delete grade with existing classes. Please delete all classes first.');
      }
      
      await _firestore
          .collection('schools')
          .doc(schoolId)
          .collection('grades')
          .doc(gradeId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete grade: $e');
    }
  }
  
  // Get a specific grade
  Future<GradeModel?> getGrade(String schoolId, String gradeId) async {
    try {
      final doc = await _firestore
          .collection('schools')
          .doc(schoolId)
          .collection('grades')
          .doc(gradeId)
          .get();
      
      if (doc.exists) {
        return GradeModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch grade: $e');
    }
  }
  
  // Create predefined grades for a school type
  Future<void> createPredefinedGrades(String schoolId, SchoolType schoolType) async {
    try {
      List<Map<String, dynamic>> gradesToCreate = [];
      
      switch (schoolType) {
        case SchoolType.primary:
          gradesToCreate = GradeStructure.getPrimaryGrades();
          break;
        case SchoolType.secondary:
          gradesToCreate = GradeStructure.getSecondaryGrades();
          break;
        case SchoolType.combined:
          gradesToCreate = [...GradeStructure.getPrimaryGrades(), ...GradeStructure.getSecondaryGrades()];
          break;
      }
      
      final batch = _firestore.batch();
      
      for (final gradeData in gradesToCreate) {
        final gradeRef = _firestore
            .collection('schools')
            .doc(schoolId)
            .collection('grades')
            .doc();
        
        final grade = GradeModel(
          id: gradeRef.id,
          schoolId: schoolId,
          gradeName: gradeData['name'],
          gradeLevel: gradeData['level'],
          schoolType: schoolType,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          createdBy: 'system', // System-generated grades
        );
        
        batch.set(gradeRef, grade.toMap());
      }
      
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to create predefined grades: $e');
    }
  }
  
  // Stream grades for real-time updates
  Stream<List<GradeModel>> streamGradesBySchool(String schoolId) {
    return _firestore
        .collection('schools')
        .doc(schoolId)
        .collection('grades')
        .orderBy('gradeLevel')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => GradeModel.fromMap(doc.data()))
            .toList());
  }
}