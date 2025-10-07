import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/absence_model.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';
import 'notification_service.dart';

class AbsenceService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();

  // Submit absence report by parent
  Future<String> submitAbsenceReport({
    required String childId,
    required String parentId,
    required String schoolId,
    required DateTime startDate,
    required DateTime endDate,
    required AbsenceType type,
    required String reason,
    List<String> attachments = const [],
  }) async {
    try {
      // Get child's teacher
      final childDoc = await _firestore.collection('users').doc(childId).get();
      final childData = childDoc.data();
      final teacherId = childData?['teacherId'];

      final absenceId = _firestore.collection('absences').doc().id;
      final now = DateTime.now();

      final absence = AbsenceModel(
        id: absenceId,
        childId: childId,
        parentId: parentId,
        schoolId: schoolId,
        teacherId: teacherId,
        startDate: startDate,
        endDate: endDate,
        type: type,
        reason: reason,
        status: AbsenceStatus.pending,
        createdAt: now,
        updatedAt: now,
        attachments: attachments,
      );

      await _firestore.collection('absences').doc(absenceId).set(absence.toMap());

      // Notify teacher and school admin
      await _notifyAbsenceSubmitted(absence);

      return absenceId;
    } catch (e) {
      throw Exception('Failed to submit absence report: $e');
    }
  }

  // Approve/reject absence by teacher or admin
  Future<void> updateAbsenceStatus({
    required String absenceId,
    required AbsenceStatus status,
    required String approvedBy,
    String? rejectionReason,
  }) async {
    try {
      final updateData = {
        'status': status.toString().split('.').last,
        'approvedBy': approvedBy,
        'approvedAt': status == AbsenceStatus.approved 
            ? Timestamp.fromDate(DateTime.now()) 
            : null,
        'rejectionReason': rejectionReason,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      };

      await _firestore.collection('absences').doc(absenceId).update(updateData);

      // Get absence details for notification
      final absenceDoc = await _firestore.collection('absences').doc(absenceId).get();
      final absence = AbsenceModel.fromMap(absenceDoc.data()!);

      // Notify parent of status change
      await _notifyAbsenceStatusChanged(absence, status);
    } catch (e) {
      throw Exception('Failed to update absence status: $e');
    }
  }

  // Get absences for a specific child
  Stream<List<AbsenceModel>> getChildAbsences(String childId) {
    return _firestore
        .collection('absences')
        .where('childId', isEqualTo: childId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AbsenceModel.fromMap(doc.data()))
            .toList());
  }

  // Get pending absences for teacher
  Stream<List<AbsenceModel>> getTeacherPendingAbsences(String teacherId) {
    return _firestore
        .collection('absences')
        .where('teacherId', isEqualTo: teacherId)
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AbsenceModel.fromMap(doc.data()))
            .toList());
  }

  // Get all absences for school admin
  Stream<List<AbsenceModel>> getSchoolAbsences(String schoolId) {
    return _firestore
        .collection('absences')
        .where('schoolId', isEqualTo: schoolId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AbsenceModel.fromMap(doc.data()))
            .toList());
  }

  // Get absence statistics for a date range
  Future<Map<String, int>> getAbsenceStatistics({
    required String schoolId,
    required DateTime startDate,
    required DateTime endDate,
    String? teacherId,
  }) async {
    try {
      Query query = _firestore
          .collection('absences')
          .where('schoolId', isEqualTo: schoolId)
          .where('startDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('startDate', isLessThanOrEqualTo: Timestamp.fromDate(endDate));

      if (teacherId != null) {
        query = query.where('teacherId', isEqualTo: teacherId);
      }

      final snapshot = await query.get();
      final absences = snapshot.docs
          .map((doc) => AbsenceModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      final stats = <String, int>{
        'total': absences.length,
        'pending': absences.where((a) => a.status == AbsenceStatus.pending).length,
        'approved': absences.where((a) => a.status == AbsenceStatus.approved).length,
        'rejected': absences.where((a) => a.status == AbsenceStatus.rejected).length,
        'sick': absences.where((a) => a.type == AbsenceType.sick).length,
        'family': absences.where((a) => a.type == AbsenceType.family).length,
        'medical': absences.where((a) => a.type == AbsenceType.medical).length,
        'vacation': absences.where((a) => a.type == AbsenceType.vacation).length,
        'other': absences.where((a) => a.type == AbsenceType.other).length,
      };

      return stats;
    } catch (e) {
      throw Exception('Failed to get absence statistics: $e');
    }
  }

  // Private method to notify when absence is submitted
  Future<void> _notifyAbsenceSubmitted(AbsenceModel absence) async {
    try {
      // Get child and parent details
      final childDoc = await _firestore.collection('users').doc(absence.childId).get();
      final parentDoc = await _firestore.collection('users').doc(absence.parentId).get();
      
      final childName = childDoc.data()?['name'] ?? 'Student';
      final parentName = parentDoc.data()?['name'] ?? 'Parent';

      // Notify teacher if assigned
      if (absence.teacherId != null) {
        await _notificationService.createNotification(
          schoolId: absence.schoolId,
          recipientId: absence.teacherId!,
          title: 'New Absence Report',
          message: '$parentName has reported that $childName will be absent from ${_formatDate(absence.startDate)} to ${_formatDate(absence.endDate)}. Reason: ${absence.reason}',
          type: NotificationType.absence,
          relatedChildId: absence.childId,
          metadata: {
            'absenceId': absence.id,
            'childId': absence.childId,
            'type': 'absence_submitted',
          },
        );
      }

      // Notify school admin
      final schoolAdmins = await _firestore
          .collection('users')
          .where('schoolId', isEqualTo: absence.schoolId)
          .where('role', isEqualTo: 'school')
          .get();

      for (final adminDoc in schoolAdmins.docs) {
        await _notificationService.createNotification(
          schoolId: absence.schoolId,
          recipientId: adminDoc.id,
          title: 'New Absence Report',
          message: '$parentName has reported that $childName will be absent from ${_formatDate(absence.startDate)} to ${_formatDate(absence.endDate)}.',
          type: NotificationType.absence,
          relatedChildId: absence.childId,
          metadata: {
            'absenceId': absence.id,
            'childId': absence.childId,
            'type': 'absence_submitted',
          },
        );
      }
    } catch (e) {
      print('Error notifying absence submission: $e');
    }
  }

  // Private method to notify when absence status changes
  Future<void> _notifyAbsenceStatusChanged(AbsenceModel absence, AbsenceStatus status) async {
    try {
      final childDoc = await _firestore.collection('users').doc(absence.childId).get();
      final childName = childDoc.data()?['name'] ?? 'Student';

      String title = '';
      String message = '';

      switch (status) {
        case AbsenceStatus.approved:
          title = 'Absence Approved';
          message = 'Your absence request for $childName from ${_formatDate(absence.startDate)} to ${_formatDate(absence.endDate)} has been approved.';
          break;
        case AbsenceStatus.rejected:
          title = 'Absence Rejected';
          message = 'Your absence request for $childName from ${_formatDate(absence.startDate)} to ${_formatDate(absence.endDate)} has been rejected.';
          if (absence.rejectionReason != null) {
            message += ' Reason: ${absence.rejectionReason}';
          }
          break;
        default:
          return;
      }

      await _notificationService.createNotification(
        schoolId: absence.schoolId,
        recipientId: absence.parentId,
        title: title,
        message: message,
        type: NotificationType.absence,
        relatedChildId: absence.childId,
        metadata: {
          'absenceId': absence.id,
          'childId': absence.childId,
          'type': 'absence_status_changed',
          'status': status.toString().split('.').last,
        },
      );
    } catch (e) {
      print('Error notifying absence status change: $e');
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}