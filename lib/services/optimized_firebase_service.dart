import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/school_model.dart';
import '../models/child_model.dart';
import '../models/staff_model.dart';

/// Optimized Firebase service with caching and efficient queries
class OptimizedFirebaseService {
  static final OptimizedFirebaseService _instance = OptimizedFirebaseService._internal();
  factory OptimizedFirebaseService() => _instance;
  OptimizedFirebaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Cache for frequently accessed data
  final Map<String, dynamic> _cache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  static const Duration _cacheExpiry = Duration(minutes: 5);

  /// Check if cached data is still valid
  bool _isCacheValid(String key) {
    final timestamp = _cacheTimestamps[key];
    if (timestamp == null) return false;
    return DateTime.now().difference(timestamp) < _cacheExpiry;
  }

  /// Get data from cache or fetch from Firestore
  Future<T?> _getCachedOrFetch<T>(
    String cacheKey,
    Future<T?> Function() fetchFunction,
  ) async {
    if (_isCacheValid(cacheKey) && _cache.containsKey(cacheKey)) {
      return _cache[cacheKey] as T?;
    }

    final data = await fetchFunction();
    if (data != null) {
      _cache[cacheKey] = data;
      _cacheTimestamps[cacheKey] = DateTime.now();
    }
    return data;
  }

  /// Clear cache for specific key or all cache
  void clearCache([String? key]) {
    if (key != null) {
      _cache.remove(key);
      _cacheTimestamps.remove(key);
    } else {
      _cache.clear();
      _cacheTimestamps.clear();
    }
  }

  // ============================================================================
  // USER OPERATIONS
  // ============================================================================

  /// Get current user data with caching
  Future<UserModel?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    return _getCachedOrFetch<UserModel>(
      'user_${user.uid}',
      () async {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        return doc.exists ? UserModel.fromMap(doc.data()!) : null;
      },
    );
  }

  /// Batch get users by IDs (more efficient than individual queries)
  Future<List<UserModel>> getUsersByIds(List<String> userIds) async {
    if (userIds.isEmpty) return [];

    // Split into chunks of 10 (Firestore limit for 'in' queries)
    final chunks = <List<String>>[];
    for (int i = 0; i < userIds.length; i += 10) {
      chunks.add(userIds.sublist(i, i + 10 > userIds.length ? userIds.length : i + 10));
    }

    final List<UserModel> users = [];
    for (final chunk in chunks) {
      final query = await _firestore
          .collection('users')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      
      users.addAll(query.docs.map((doc) => UserModel.fromMap(doc.data())));
    }

    return users;
  }

  // ============================================================================
  // SCHOOL OPERATIONS
  // ============================================================================

  /// Get school with caching
  Future<SchoolModel?> getSchool(String schoolId) async {
    return _getCachedOrFetch<SchoolModel>(
      'school_$schoolId',
      () async {
        final doc = await _firestore.collection('schools').doc(schoolId).get();
        return doc.exists ? SchoolModel.fromMap(doc.data()!) : null;
      },
    );
  }

  /// Search schools with optimized query
  Future<List<SchoolModel>> searchSchools({
    String? name,
    String? province,
    int limit = 20,
  }) async {
    Query query = _firestore
        .collection('schools')
        .where('isActive', isEqualTo: true)
        .limit(limit);

    if (province != null && province.isNotEmpty) {
      query = query.where('province', isEqualTo: province);
    }

    final querySnapshot = await query.get();
    List<SchoolModel> schools = querySnapshot.docs
        .map((doc) => SchoolModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList();

    // Client-side filtering for name (since Firestore doesn't support case-insensitive search)
    if (name != null && name.isNotEmpty) {
      schools = schools
          .where((school) => school.name.toLowerCase().contains(name.toLowerCase()))
          .toList();
    }

    return schools;
  }

  /// Get school statistics (cached for performance)
  Future<Map<String, int>> getSchoolStats(String schoolId) async {
    final result = await _getCachedOrFetch<Map<String, int>>(
      'school_stats_$schoolId',
      () async {
        // Use aggregation queries for better performance
        final futures = await Future.wait([
          _firestore
              .collection('children')
              .where('schoolId', isEqualTo: schoolId)
              .where('isActive', isEqualTo: true)
              .count()
              .get(),
          _firestore
              .collection('staff')
              .where('schoolId', isEqualTo: schoolId)
              .where('isActive', isEqualTo: true)
              .count()
              .get(),
        ]);

        return {
          'totalStudents': futures[0].count ?? 0,
          'totalStaff': futures[1].count ?? 0,
        };
      },
    );
    
    return result ?? {'totalStudents': 0, 'totalStaff': 0};
  }

  // ============================================================================
  // CHILDREN OPERATIONS
  // ============================================================================

  /// Get children for a guardian with optimized query
  Future<List<ChildModel>> getChildrenForGuardian(String guardianId) async {
    // Use array-contains for guardian relationships
    final query = await _firestore
        .collection('children')
        .where('guardians', arrayContains: guardianId)
        .where('isActive', isEqualTo: true)
        .orderBy('firstName')
        .get();

    return query.docs.map((doc) => ChildModel.fromMap(doc.data())).toList();
  }

  /// Get children for a school with pagination
  Future<List<ChildModel>> getChildrenForSchool(
    String schoolId, {
    String? grade,
    DocumentSnapshot? lastDocument,
    int limit = 50,
  }) async {
    Query query = _firestore
        .collection('children')
        .where('schoolId', isEqualTo: schoolId)
        .where('isActive', isEqualTo: true);

    if (grade != null) {
      query = query.where('grade', isEqualTo: grade);
    }

    query = query.orderBy('lastName').limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    final querySnapshot = await query.get();
    return querySnapshot.docs.map((doc) => ChildModel.fromMap(doc.data() as Map<String, dynamic>)).toList();
  }

  /// Batch update children (more efficient than individual updates)
  Future<void> batchUpdateChildren(List<ChildModel> children) async {
    final batch = _firestore.batch();
    
    for (final child in children) {
      final docRef = _firestore.collection('children').doc(child.id);
      batch.update(docRef, child.toMap());
    }

    await batch.commit();
    
    // Clear related cache
    for (final child in children) {
      clearCache('child_${child.id}');
    }
  }

  // ============================================================================
  // STAFF OPERATIONS
  // ============================================================================

  /// Get staff for a school with role filtering
  Future<List<StaffModel>> getSchoolStaff(
    String schoolId, {
    String? role,
    bool activeOnly = true,
  }) async {
    Query query = _firestore
        .collection('staff')
        .where('schoolId', isEqualTo: schoolId);

    if (activeOnly) {
      query = query.where('isActive', isEqualTo: true);
    }

    if (role != null) {
      query = query.where('role', isEqualTo: role);
    }

    final querySnapshot = await query.get();
    return querySnapshot.docs.map((doc) => StaffModel.fromMap(doc.data() as Map<String, dynamic>)).toList();
  }

  // ============================================================================
  // EVENT OPERATIONS
  // ============================================================================

  /// Get events for a school with date filtering
  Future<List<Map<String, dynamic>>> getSchoolEvents(
    String schoolId, {
    DateTime? startDate,
    DateTime? endDate,
    List<String>? eventTypes,
    int limit = 100,
  }) async {
    Query query = _firestore
        .collection('events')
        .where('schoolId', isEqualTo: schoolId)
        .where('isActive', isEqualTo: true);

    if (startDate != null) {
      query = query.where('startDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
    }

    if (endDate != null) {
      query = query.where('startDate', isLessThanOrEqualTo: Timestamp.fromDate(endDate));
    }

    if (eventTypes != null && eventTypes.isNotEmpty) {
      query = query.where('type', whereIn: eventTypes);
    }

    query = query.orderBy('startDate').limit(limit);

    final querySnapshot = await query.get();
    return querySnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }

  // ============================================================================
  // NOTIFICATION OPERATIONS
  // ============================================================================

  /// Get notifications for a user with pagination
  Future<List<Map<String, dynamic>>> getUserNotifications(
    String userId, {
    bool unreadOnly = false,
    DocumentSnapshot? lastDocument,
    int limit = 20,
  }) async {
    Query query = _firestore
        .collection('notifications')
        .where('recipientId', isEqualTo: userId);

    if (unreadOnly) {
      query = query.where('isRead', isEqualTo: false);
    }

    query = query.orderBy('createdAt', descending: true).limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    final querySnapshot = await query.get();
    return querySnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  }

  /// Mark notifications as read (batch operation)
  Future<void> markNotificationsAsRead(List<String> notificationIds) async {
    final batch = _firestore.batch();
    final now = Timestamp.fromDate(DateTime.now());

    for (final notificationId in notificationIds) {
      final docRef = _firestore.collection('notifications').doc(notificationId);
      batch.update(docRef, {
        'isRead': true,
        'readAt': now,
      });
    }

    await batch.commit();
  }

  // ============================================================================
  // ANALYTICS AND REPORTING
  // ============================================================================

  /// Get attendance statistics for a school
  Future<Map<String, dynamic>> getAttendanceStats(
    String schoolId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    // This would typically use Cloud Functions for complex aggregations
    // For now, implementing a simplified version
    
    final childrenQuery = await _firestore
        .collection('children')
        .where('schoolId', isEqualTo: schoolId)
        .where('isActive', isEqualTo: true)
        .get();

    final totalStudents = childrenQuery.docs.length;
    
    // In a real implementation, you'd aggregate attendance data
    // This is a placeholder for the structure
    return {
      'totalStudents': totalStudents,
      'averageAttendance': 0.95, // Placeholder
      'totalAbsences': 0, // Placeholder
      'dateRange': {
        'start': startDate.toIso8601String(),
        'end': endDate.toIso8601String(),
      },
    };
  }

  // ============================================================================
  // UTILITY METHODS
  // ============================================================================

  /// Enable offline persistence
  Future<void> enableOfflinePersistence() async {
    try {
      await _firestore.enablePersistence(
        const PersistenceSettings(synchronizeTabs: true),
      );
    } catch (e) {
      print('Error enabling offline persistence: $e');
    }
  }

  /// Listen to real-time updates with error handling
  Stream<T> listenToDocument<T>(
    String collection,
    String documentId,
    T Function(Map<String, dynamic>) fromMap,
  ) {
    return _firestore
        .collection(collection)
        .doc(documentId)
        .snapshots()
        .map((snapshot) {
          if (snapshot.exists) {
            return fromMap(snapshot.data()!);
          }
          throw Exception('Document not found');
        })
        .handleError((error) {
          print('Error listening to document: $error');
        });
  }

  /// Listen to collection changes with filtering
  Stream<List<T>> listenToCollection<T>(
    String collection,
    T Function(Map<String, dynamic>) fromMap, {
    Map<String, dynamic>? where,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) {
    Query query = _firestore.collection(collection);

    if (where != null) {
      where.forEach((field, value) {
        query = query.where(field, isEqualTo: value);
      });
    }

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    }).handleError((error) {
      print('Error listening to collection: $error');
    });
  }

  /// Dispose resources and clear cache
  void dispose() {
    clearCache();
  }
}