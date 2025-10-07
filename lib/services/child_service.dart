import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/child_model.dart';

class ChildService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add a new child
  Future<void> addChild(ChildModel child) async {
    try {
      await _firestore.collection('children').doc(child.id).set(child.toMap());
    } catch (e) {
      print('Error adding child: $e');
      rethrow;
    }
  }

  // Get child by ID
  Future<ChildModel?> getChildById(String childId) async {
    try {
      final doc = await _firestore.collection('children').doc(childId).get();
      if (doc.exists) {
        return ChildModel.fromMap(doc.data()!);
      }
    } catch (e) {
      print('Error getting child: $e');
    }
    return null;
  }

  // Get all children for a parent
  Future<List<ChildModel>> getChildrenByParent(String parentId) async {
    try {
      final query = await _firestore
          .collection('children')
          .where('parentId', isEqualTo: parentId)
          .where('isActive', isEqualTo: true)
          .orderBy('firstName')
          .get();

      return query.docs
          .map((doc) => ChildModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error getting children by parent: $e');
      return [];
    }
  }

  // Get all children in a school
  Future<List<ChildModel>> getChildrenBySchool(String schoolId) async {
    try {
      final query = await _firestore
          .collection('children')
          .where('schoolId', isEqualTo: schoolId)
          .where('isActive', isEqualTo: true)
          .orderBy('grade')
          .orderBy('lastName')
          .get();

      return query.docs
          .map((doc) => ChildModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error getting children by school: $e');
      return [];
    }
  }

  // Get children by school and grade
  Future<List<ChildModel>> getChildrenBySchoolAndGrade(String schoolId, ChildGrade grade) async {
    try {
      final query = await _firestore
          .collection('children')
          .where('schoolId', isEqualTo: schoolId)
          .where('grade', isEqualTo: grade.toString().split('.').last)
          .where('isActive', isEqualTo: true)
          .orderBy('lastName')
          .get();

      return query.docs
          .map((doc) => ChildModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error getting children by school and grade: $e');
      return [];
    }
  }

  // Update child information
  Future<void> updateChild(ChildModel child) async {
    try {
      await _firestore
          .collection('children')
          .doc(child.id)
          .update(child.copyWith(updatedAt: DateTime.now()).toMap());
    } catch (e) {
      print('Error updating child: $e');
      rethrow;
    }
  }

  // Delete child (soft delete)
  Future<void> deleteChild(String childId) async {
    try {
      await _firestore.collection('children').doc(childId).update({
        'isActive': false,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      print('Error deleting child: $e');
      rethrow;
    }
  }

  // Transfer child to a different school
  Future<void> transferChild(String childId, String newSchoolId) async {
    try {
      await _firestore.collection('children').doc(childId).update({
        'schoolId': newSchoolId,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      print('Error transferring child: $e');
      rethrow;
    }
  }

  // Search children by name within a school
  Future<List<ChildModel>> searchChildrenInSchool(String schoolId, String searchTerm) async {
    try {
      final query = await _firestore
          .collection('children')
          .where('schoolId', isEqualTo: schoolId)
          .where('isActive', isEqualTo: true)
          .get();

      final children = query.docs
          .map((doc) => ChildModel.fromMap(doc.data()))
          .toList();

      // Filter by name (case-insensitive)
      return children
          .where((child) =>
              child.fullName.toLowerCase().contains(searchTerm.toLowerCase()) ||
              child.firstName.toLowerCase().contains(searchTerm.toLowerCase()) ||
              child.lastName.toLowerCase().contains(searchTerm.toLowerCase()))
          .toList();
    } catch (e) {
      print('Error searching children: $e');
      return [];
    }
  }

  // Get children count by school
  Future<int> getChildrenCountBySchool(String schoolId) async {
    try {
      final query = await _firestore
          .collection('children')
          .where('schoolId', isEqualTo: schoolId)
          .where('isActive', isEqualTo: true)
          .get();

      return query.docs.length;
    } catch (e) {
      print('Error getting children count: $e');
      return 0;
    }
  }

  // Get children count by parent
  Future<int> getChildrenCountByParent(String parentId) async {
    try {
      final query = await _firestore
          .collection('children')
          .where('parentId', isEqualTo: parentId)
          .where('isActive', isEqualTo: true)
          .get();

      return query.docs.length;
    } catch (e) {
      print('Error getting children count by parent: $e');
      return 0;
    }
  }

  // Check if parent has children in a specific school
  Future<bool> hasChildrenInSchool(String parentId, String schoolId) async {
    try {
      final query = await _firestore
          .collection('children')
          .where('parentId', isEqualTo: parentId)
          .where('schoolId', isEqualTo: schoolId)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      return query.docs.isNotEmpty;
    } catch (e) {
      print('Error checking children in school: $e');
      return false;
    }
  }
}