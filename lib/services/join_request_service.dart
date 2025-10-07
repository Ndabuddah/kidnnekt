import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/join_request_model.dart';
import '../models/user_model.dart';

class JoinRequestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'join_requests';

  // Create a new join request
  Future<String> createJoinRequest({
    required String userId,
    required String schoolId,
    required RequestType requestType,
    required String userFirstName,
    required String userLastName,
    required String userEmail,
    required String userPhoneNumber,
    String? message,
  }) async {
    try {
      // Check if user already has a pending request for this school
      final existingRequest = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('schoolId', isEqualTo: schoolId)
          .where('status', isEqualTo: RequestStatus.pending.name)
          .get();

      if (existingRequest.docs.isNotEmpty) {
        throw Exception('You already have a pending request for this school');
      }

      final docRef = _firestore.collection(_collection).doc();
      final request = JoinRequestModel(
        id: docRef.id,
        userId: userId,
        schoolId: schoolId,
        requestType: requestType,
        status: RequestStatus.pending,
        userFirstName: userFirstName,
        userLastName: userLastName,
        userEmail: userEmail,
        userPhoneNumber: userPhoneNumber,
        message: message,
        createdAt: DateTime.now(),
      );

      await docRef.set(request.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create join request: $e');
    }
  }

  // Get all pending requests for a school
  Future<List<JoinRequestModel>> getPendingRequestsForSchool(String schoolId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('schoolId', isEqualTo: schoolId)
          .where('status', isEqualTo: RequestStatus.pending.name)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => JoinRequestModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get pending requests: $e');
    }
  }

  // Get all requests for a school (all statuses)
  Future<List<JoinRequestModel>> getAllRequestsForSchool(String schoolId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('schoolId', isEqualTo: schoolId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => JoinRequestModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get requests: $e');
    }
  }

  // Get requests by user
  Future<List<JoinRequestModel>> getRequestsByUser(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => JoinRequestModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user requests: $e');
    }
  }

  // Approve a join request
  Future<void> approveRequest(String requestId, String adminUserId) async {
    try {
      final requestDoc = await _firestore.collection(_collection).doc(requestId).get();
      if (!requestDoc.exists) {
        throw Exception('Request not found');
      }

      final request = JoinRequestModel.fromMap(requestDoc.data()!);
      
      // Update the request status
      await _firestore.collection(_collection).doc(requestId).update({
        'status': RequestStatus.approved.name,
        'respondedAt': Timestamp.fromDate(DateTime.now()),
        'respondedBy': adminUserId,
      });

      // Update user's schoolId
      await _firestore.collection('users').doc(request.userId).update({
        'schoolId': request.schoolId,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      // Add user to school's staff list if it's a staff request
      if (request.requestType == RequestType.staff) {
        await _firestore.collection('schools').doc(request.schoolId).update({
          'staffIds': FieldValue.arrayUnion([request.userId]),
          'updatedAt': Timestamp.fromDate(DateTime.now()),
        });
      }
    } catch (e) {
      throw Exception('Failed to approve request: $e');
    }
  }

  // Reject a join request
  Future<void> rejectRequest(String requestId, String adminUserId, String rejectionReason) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'status': RequestStatus.rejected.name,
        'respondedAt': Timestamp.fromDate(DateTime.now()),
        'respondedBy': adminUserId,
        'rejectionReason': rejectionReason,
      });
    } catch (e) {
      throw Exception('Failed to reject request: $e');
    }
  }

  // Get a specific request by ID
  Future<JoinRequestModel?> getRequestById(String requestId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(requestId).get();
      if (doc.exists) {
        return JoinRequestModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get request: $e');
    }
  }

  // Stream pending requests for a school (real-time updates)
  Stream<List<JoinRequestModel>> streamPendingRequestsForSchool(String schoolId) {
    return _firestore
        .collection(_collection)
        .where('schoolId', isEqualTo: schoolId)
        .where('status', isEqualTo: RequestStatus.pending.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => JoinRequestModel.fromMap(doc.data()))
            .toList());
  }

  // Delete a request (admin only)
  Future<void> deleteRequest(String requestId) async {
    try {
      await _firestore.collection(_collection).doc(requestId).delete();
    } catch (e) {
      throw Exception('Failed to delete request: $e');
    }
  }
}