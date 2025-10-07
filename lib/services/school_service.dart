import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/school_model.dart';
import '../models/staff_request_model.dart';
import '../models/staff_model.dart';

class SchoolService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create a new school
  Future<void> createSchool(SchoolModel school) async {
    try {
      await _firestore.collection('schools').doc(school.id).set(school.toMap());
    } catch (e) {
      print('Error creating school: $e');
      rethrow;
    }
  }

  // Get school by ID
  Future<SchoolModel?> getSchoolById(String schoolId) async {
    try {
      final doc = await _firestore.collection('schools').doc(schoolId).get();
      if (doc.exists) {
        return SchoolModel.fromMap(doc.data()!);
      }
    } catch (e) {
      print('Error getting school: $e');
    }
    return null;
  }

  // Get school by admin user ID
  Future<SchoolModel?> getSchoolByAdminId(String adminUserId) async {
    try {
      final query = await _firestore
          .collection('schools')
          .where('adminUserId', isEqualTo: adminUserId)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return SchoolModel.fromMap(query.docs.first.data());
      }
    } catch (e) {
      print('Error getting school by admin ID: $e');
    }
    return null;
  }

  // Search schools by name and province
  Future<List<SchoolModel>> searchSchools({
    String? name,
    String? province,
  }) async {
    try {
      Query query = _firestore
          .collection('schools')
          .where('isActive', isEqualTo: true);

      if (province != null && province.isNotEmpty) {
        query = query.where('province', isEqualTo: province);
      }

      final querySnapshot = await query.get();
      List<SchoolModel> schools = querySnapshot.docs
          .map((doc) => SchoolModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      // Filter by name if provided (case-insensitive)
      if (name != null && name.isNotEmpty) {
        schools = schools
            .where((school) =>
                school.name.toLowerCase().contains(name.toLowerCase()))
            .toList();
      }

      return schools;
    } catch (e) {
      print('Error searching schools: $e');
      return [];
    }
  }

  // Enhanced search for staff and parents - search by name, email, province, city
  Future<List<SchoolModel>> searchSchoolsAdvanced({
    String? searchTerm,
    String? province,
    String? city,
  }) async {
    try {
      Query query = _firestore
          .collection('schools')
          .where('isActive', isEqualTo: true);

      // Filter by province if provided
      if (province != null && province.isNotEmpty) {
        query = query.where('province', isEqualTo: province);
      }

      // Filter by city if provided
      if (city != null && city.isNotEmpty) {
        query = query.where('city', isEqualTo: city);
      }

      final querySnapshot = await query.get();
      List<SchoolModel> schools = querySnapshot.docs
          .map((doc) => SchoolModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      // Filter by search term (name or email) if provided
      if (searchTerm != null && searchTerm.isNotEmpty) {
        final lowerSearchTerm = searchTerm.toLowerCase();
        schools = schools.where((school) {
          return school.name.toLowerCase().contains(lowerSearchTerm) ||
                 school.contactEmail.toLowerCase().contains(lowerSearchTerm);
        }).toList();
      }

      // Sort by name for consistent results
      schools.sort((a, b) => a.name.compareTo(b.name));

      return schools;
    } catch (e) {
      print('Error searching schools advanced: $e');
      return [];
    }
  }

  // Search schools by email specifically
  Future<List<SchoolModel>> searchSchoolsByEmail(String email) async {
    try {
      final querySnapshot = await _firestore
          .collection('schools')
          .where('isActive', isEqualTo: true)
          .where('contactEmail', isEqualTo: email.toLowerCase())
          .get();

      return querySnapshot.docs
          .map((doc) => SchoolModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error searching schools by email: $e');
      return [];
    }
  }

  // Get schools by province and city
  Future<List<SchoolModel>> getSchoolsByLocation({
    required String province,
    String? city,
  }) async {
    try {
      Query query = _firestore
          .collection('schools')
          .where('province', isEqualTo: province)
          .where('isActive', isEqualTo: true);

      if (city != null && city.isNotEmpty) {
        query = query.where('city', isEqualTo: city);
      }

      final querySnapshot = await query.orderBy('name').get();

      return querySnapshot.docs
          .map((doc) => SchoolModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting schools by location: $e');
      return [];
    }
  }

  // Get all schools in a province
  Future<List<SchoolModel>> getSchoolsByProvince(String province) async {
    try {
      final query = await _firestore
          .collection('schools')
          .where('province', isEqualTo: province)
          .where('isActive', isEqualTo: true)
          .orderBy('name')
          .get();

      return query.docs
          .map((doc) => SchoolModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error getting schools by province: $e');
      return [];
    }
  }

  // Get all active schools
  Future<List<SchoolModel>> getAllSchools() async {
    try {
      final query = await _firestore
          .collection('schools')
          .where('isActive', isEqualTo: true)
          .orderBy('name')
          .get();

      return query.docs
          .map((doc) => SchoolModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error getting all schools: $e');
      return [];
    }
  }

  // Update school information
  Future<void> updateSchool(SchoolModel school) async {
    try {
      await _firestore
          .collection('schools')
          .doc(school.id)
          .update(school.toMap());
    } catch (e) {
      print('Error updating school: $e');
      rethrow;
    }
  }

  // Add staff member to school
  Future<void> addStaffToSchool(String schoolId, String staffUserId) async {
    try {
      await _firestore.collection('schools').doc(schoolId).update({
        'staffIds': FieldValue.arrayUnion([staffUserId]),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      print('Error adding staff to school: $e');
      rethrow;
    }
  }

  // Remove staff member from school
  Future<void> removeStaffFromSchool(String schoolId, String staffUserId) async {
    try {
      await _firestore.collection('schools').doc(schoolId).update({
        'staffIds': FieldValue.arrayRemove([staffUserId]),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      print('Error removing staff from school: $e');
      rethrow;
    }
  }

  // Get staff requests for a school
  Future<List<StaffRequestModel>> getStaffRequestsForSchool(String schoolId) async {
    try {
      final query = await _firestore
          .collection('staff_requests')
          .where('schoolId', isEqualTo: schoolId)
          .orderBy('requestDate', descending: true)
          .get();

      return query.docs
          .map((doc) => StaffRequestModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error getting staff requests: $e');
      return [];
    }
  }

  // Get pending staff requests for a school
  Future<List<StaffRequestModel>> getPendingStaffRequests(String schoolId) async {
    try {
      final query = await _firestore
          .collection('staff_requests')
          .where('schoolId', isEqualTo: schoolId)
          .where('status', isEqualTo: 'pending')
          .orderBy('requestDate', descending: true)
          .get();

      return query.docs
          .map((doc) => StaffRequestModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error getting pending staff requests: $e');
      return [];
    }
  }

  // Get school staff members
  Future<List<StaffModel>> getSchoolStaff(String schoolId) async {
    try {
      final query = await _firestore
          .collection('staff')
          .where('schoolId', isEqualTo: schoolId)
          .where('isActive', isEqualTo: true)
          .get();

      return query.docs
          .map((doc) => StaffModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error getting school staff: $e');
      return [];
    }
  }

  // Delete school (soft delete)
  Future<void> deleteSchool(String schoolId) async {
    try {
      await _firestore.collection('schools').doc(schoolId).update({
        'isActive': false,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      print('Error deleting school: $e');
      rethrow;
    }
  }
}