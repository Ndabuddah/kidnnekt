import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/staff_request_model.dart';
import '../models/staff_model.dart';
import '../models/user_model.dart';

class StaffService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Submit a staff request to join a school
  Future<void> submitStaffRequest(StaffRequestModel request) async {
    try {
      await _firestore
          .collection('staff_requests')
          .doc(request.id)
          .set(request.toMap());
    } catch (e) {
      print('Error submitting staff request: $e');
      rethrow;
    }
  }

  // Get staff request by ID
  Future<StaffRequestModel?> getStaffRequestById(String requestId) async {
    try {
      final doc = await _firestore
          .collection('staff_requests')
          .doc(requestId)
          .get();
      if (doc.exists) {
        return StaffRequestModel.fromMap(doc.data()!);
      }
    } catch (e) {
      print('Error getting staff request: $e');
    }
    return null;
  }

  // Get staff requests by user ID
  Future<List<StaffRequestModel>> getStaffRequestsByUserId(String userId) async {
    try {
      final query = await _firestore
          .collection('staff_requests')
          .where('staffUserId', isEqualTo: userId)
          .orderBy('requestDate', descending: true)
          .get();

      return query.docs
          .map((doc) => StaffRequestModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error getting staff requests by user ID: $e');
      return [];
    }
  }

  // Update staff request status
  Future<void> updateStaffRequestStatus({
    required String requestId,
    required StaffRequestStatus status,
    String? responseMessage,
    String? reviewedBy,
  }) async {
    try {
      final updateData = {
        'status': status.toString().split('.').last,
        'responseDate': Timestamp.fromDate(DateTime.now()),
      };

      if (responseMessage != null) {
        updateData['responseMessage'] = responseMessage;
      }

      if (reviewedBy != null) {
        updateData['reviewedBy'] = reviewedBy;
      }

      await _firestore
          .collection('staff_requests')
          .doc(requestId)
          .update(updateData);
    } catch (e) {
      print('Error updating staff request status: $e');
      rethrow;
    }
  }

  // Approve staff request and create staff record
  Future<void> approveStaffRequest({
    required StaffRequestModel request,
    required String reviewedBy,
    String? responseMessage,
  }) async {
    try {
      // Start a batch write
      final batch = _firestore.batch();

      // Update the request status
      final requestRef = _firestore.collection('staff_requests').doc(request.id);
      batch.update(requestRef, {
        'status': StaffRequestStatus.approved.toString().split('.').last,
        'responseDate': Timestamp.fromDate(DateTime.now()),
        'responseMessage': responseMessage ?? 'Request approved',
        'reviewedBy': reviewedBy,
      });

      // Create staff record
      final staffId = _firestore.collection('staff').doc().id;
      final staffModel = StaffModel(
        id: staffId,
        userId: request.staffUserId,
        schoolId: request.schoolId,
        role: request.staffRole,
        qualifications: request.qualifications,
        experience: request.experience,
        joinedDate: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final staffRef = _firestore.collection('staff').doc(staffId);
      batch.set(staffRef, staffModel.toMap());

      // Add staff to school's staff list
      final schoolRef = _firestore.collection('schools').doc(request.schoolId);
      batch.update(schoolRef, {
        'staffIds': FieldValue.arrayUnion([request.staffUserId]),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      // Commit the batch
      await batch.commit();
    } catch (e) {
      print('Error approving staff request: $e');
      rethrow;
    }
  }

  // Reject staff request
  Future<void> rejectStaffRequest({
    required String requestId,
    required String reviewedBy,
    String? responseMessage,
  }) async {
    try {
      await updateStaffRequestStatus(
        requestId: requestId,
        status: StaffRequestStatus.rejected,
        responseMessage: responseMessage ?? 'Request rejected',
        reviewedBy: reviewedBy,
      );
    } catch (e) {
      print('Error rejecting staff request: $e');
      rethrow;
    }
  }

  // Get staff record by user ID and school ID
  Future<StaffModel?> getStaffByUserAndSchool({
    required String userId,
    required String schoolId,
  }) async {
    try {
      final query = await _firestore
          .collection('staff')
          .where('userId', isEqualTo: userId)
          .where('schoolId', isEqualTo: schoolId)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return StaffModel.fromMap(query.docs.first.data());
      }
    } catch (e) {
      print('Error getting staff by user and school: $e');
    }
    return null;
  }

  // Get all staff records for a user
  Future<List<StaffModel>> getStaffByUserId(String userId) async {
    try {
      final query = await _firestore
          .collection('staff')
          .where('userId', isEqualTo: userId)
          .where('isActive', isEqualTo: true)
          .get();

      return query.docs
          .map((doc) => StaffModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error getting staff by user ID: $e');
      return [];
    }
  }

  // Update staff record
  Future<void> updateStaff(StaffModel staff) async {
    try {
      await _firestore
          .collection('staff')
          .doc(staff.id)
          .update(staff.toMap());
    } catch (e) {
      print('Error updating staff: $e');
      rethrow;
    }
  }

  // Remove staff from school
  Future<void> removeStaffFromSchool({
    required String staffId,
    required String userId,
    required String schoolId,
  }) async {
    try {
      final batch = _firestore.batch();

      // Deactivate staff record
      final staffRef = _firestore.collection('staff').doc(staffId);
      batch.update(staffRef, {
        'isActive': false,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      // Remove from school's staff list
      final schoolRef = _firestore.collection('schools').doc(schoolId);
      batch.update(schoolRef, {
        'staffIds': FieldValue.arrayRemove([userId]),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      await batch.commit();
    } catch (e) {
      print('Error removing staff from school: $e');
      rethrow;
    }
  }

  // Check if user has pending request for a school
  Future<bool> hasPendingRequestForSchool({
    required String userId,
    required String schoolId,
  }) async {
    try {
      final query = await _firestore
          .collection('staff_requests')
          .where('staffUserId', isEqualTo: userId)
          .where('schoolId', isEqualTo: schoolId)
          .where('status', isEqualTo: 'pending')
          .limit(1)
          .get();

      return query.docs.isNotEmpty;
    } catch (e) {
      print('Error checking pending request: $e');
      return false;
    }
  }

  // Check if user is already staff at a school
  Future<bool> isStaffAtSchool({
    required String userId,
    required String schoolId,
  }) async {
    try {
      final query = await _firestore
          .collection('staff')
          .where('userId', isEqualTo: userId)
          .where('schoolId', isEqualTo: schoolId)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      return query.docs.isNotEmpty;
    } catch (e) {
      print('Error checking staff status: $e');
      return false;
    }
  }
}