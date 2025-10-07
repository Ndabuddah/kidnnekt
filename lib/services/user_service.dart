import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }
  
  // Get user by email
  Future<UserModel?> getUserByEmail(String email) async {
    try {
      final query = await _firestore
          .collection('users')
          .where('email', isEqualTo: email.toLowerCase())
          .limit(1)
          .get();
      
      if (query.docs.isNotEmpty) {
        return UserModel.fromMap(query.docs.first.data());
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user by email: $e');
    }
  }
  
  // Get teachers by school
  Future<List<UserModel>> getTeachersBySchool(String schoolId) async {
    try {
      // First get all staff members for the school
      final staffQuery = await _firestore
          .collection('staff')
          .where('schoolId', isEqualTo: schoolId)
          .where('isActive', isEqualTo: true)
          .get();
      
      // Extract user IDs of staff members
      final staffUserIds = staffQuery.docs
          .map((doc) => doc.data()['userId'] as String)
          .toList();
      
      if (staffUserIds.isEmpty) {
        return [];
      }
      
      // Get users who are teachers and staff at this school
      final usersQuery = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'teacher')
          .where('isActive', isEqualTo: true)
          .get();
      
      // Filter users to only include those who are staff at this school
      final teachers = usersQuery.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .where((user) => staffUserIds.contains(user.id))
          .toList();
      
      // Sort by name
      teachers.sort((a, b) => '${a.firstName} ${a.lastName}'.compareTo('${b.firstName} ${b.lastName}'));
      
      return teachers;
    } catch (e) {
      throw Exception('Failed to get teachers by school: $e');
    }
  }
  
  // Get all users by role
  Future<List<UserModel>> getUsersByRole(UserRole role) async {
    try {
      final query = await _firestore
          .collection('users')
          .where('role', isEqualTo: role.name)
          .where('isActive', isEqualTo: true)
          .orderBy('firstName')
          .get();
      
      return query.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get users by role: $e');
    }
  }
  
  // Update user
  Future<void> updateUser(UserModel user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.id)
          .update(user.toMap());
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }
  
  // Create user
  Future<String> createUser(UserModel user) async {
    try {
      final docRef = await _firestore
          .collection('users')
          .add(user.toMap());
      
      // Update the user with the generated ID
      await docRef.update({'id': docRef.id});
      
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }
  
  // Delete user (soft delete)
  Future<void> deleteUser(String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .update({
            'isActive': false,
            'updatedAt': Timestamp.fromDate(DateTime.now()),
          });
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }
  
  // Search users by name or email
  Future<List<UserModel>> searchUsers(String searchTerm, {UserRole? role}) async {
    try {
      Query query = _firestore
          .collection('users')
          .where('isActive', isEqualTo: true);
      
      if (role != null) {
        query = query.where('role', isEqualTo: role.name);
      }
      
      final querySnapshot = await query.get();
      final users = querySnapshot.docs
          .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
      
      // Filter by search term (case-insensitive)
      final lowerSearchTerm = searchTerm.toLowerCase();
      return users.where((user) {
        return user.firstName.toLowerCase().contains(lowerSearchTerm) ||
               user.lastName.toLowerCase().contains(lowerSearchTerm) ||
               user.email.toLowerCase().contains(lowerSearchTerm) ||
               '${user.firstName} ${user.lastName}'.toLowerCase().contains(lowerSearchTerm);
      }).toList();
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }
  
  // Get user statistics
  Future<Map<String, int>> getUserStatistics() async {
    try {
      final usersSnapshot = await _firestore
          .collection('users')
          .where('isActive', isEqualTo: true)
          .get();
      
      final stats = <String, int>{
        'total': 0,
        'school_admin': 0,
        'teacher': 0,
        'parent': 0,
      };
      
      for (final doc in usersSnapshot.docs) {
        final user = UserModel.fromMap(doc.data());
        stats['total'] = stats['total']! + 1;
        stats[user.role.name] = (stats[user.role.name] ?? 0) + 1;
      }
      
      return stats;
    } catch (e) {
      throw Exception('Failed to get user statistics: $e');
    }
  }
  
  // Stream users for real-time updates
  Stream<List<UserModel>> streamUsersByRole(UserRole role) {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: role.name)
        .where('isActive', isEqualTo: true)
        .orderBy('firstName')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserModel.fromMap(doc.data()))
            .toList());
  }
}