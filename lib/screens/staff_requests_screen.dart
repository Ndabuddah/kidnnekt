import 'package:flutter/material.dart';
import '../models/staff_request_model.dart';
import '../models/join_request_model.dart';
import '../models/user_model.dart';
import '../services/staff_service.dart';
import '../services/school_service.dart';
import '../services/join_request_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
class StaffRequestsScreen extends StatefulWidget {
  const StaffRequestsScreen({Key? key}) : super(key: key);

  @override
  State<StaffRequestsScreen> createState() => _StaffRequestsScreenState();
}

class _StaffRequestsScreenState extends State<StaffRequestsScreen> {
  final StaffService _staffService = StaffService();
  final SchoolService _schoolService = SchoolService();
  final JoinRequestService _joinRequestService = JoinRequestService();
  final AuthService _authService = AuthService();
  List<StaffRequestModel> _staffRequests = [];
  List<JoinRequestModel> _joinRequests = [];
  bool _isLoading = true;
  String? _schoolId;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        // Get school ID from user data
        final userData = await _authService.getCurrentUserData();
        if (userData != null && userData.role == UserRole.school) {
          // Validate that the user is actually the admin of a school
          final school = await _schoolService.getSchoolByAdminId(user.uid);
          if (school != null) {
            _schoolId = school.id;
            
            // Load both staff_requests and join_requests
            final staffRequests = await _schoolService.getStaffRequestsForSchool(_schoolId!);
            final joinRequests = await _joinRequestService.getPendingRequestsForSchool(_schoolId!);
            
            // Filter join requests to only include staff requests
            final staffJoinRequests = joinRequests.where((request) => request.requestType == RequestType.staff).toList();
            
            setState(() {
              _staffRequests = staffRequests;
              _joinRequests = staffJoinRequests;
              _isLoading = false;
            });
          } else {
            setState(() {
              _isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('You do not have permission to view staff requests. Only school administrators can approve requests.')),
            );
          }
        } else {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Access denied. Only school administrators can view staff requests.')),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading requests: $e')),
      );
    }
  }

  Future<void> _approveRequest(StaffRequestModel request) async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        // Validate that the user is the admin of the school
        final school = await _schoolService.getSchoolByAdminId(user.uid);
        if (school != null && school.id == request.schoolId) {
          await _staffService.approveStaffRequest(
            request: request,
            reviewedBy: user.uid,
            responseMessage: 'Request approved by school administration',
          );
          await _loadRequests(); // Refresh the list
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Staff request approved successfully')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permission denied. You can only approve requests for your own school.')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error approving request: $e')),
      );
    }
  }

  Future<void> _rejectRequest(StaffRequestModel request) async {
    final reason = await _showRejectDialog();
    if (reason != null && reason.isNotEmpty) {
      try {
        final user = _authService.currentUser;
        if (user != null) {
          // Validate that the user is the admin of the school
          final school = await _schoolService.getSchoolByAdminId(user.uid);
          if (school != null && school.id == request.schoolId) {
            await _staffService.rejectStaffRequest(
              requestId: request.id,
              reviewedBy: user.uid,
              responseMessage: reason,
            );
            await _loadRequests(); // Refresh the list
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Staff request rejected')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Permission denied. You can only reject requests for your own school.')),
            );
          }
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error rejecting request: $e')),
        );
      }
    }
  }

  Future<String?> _showRejectDialog() async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please provide a reason for rejection:'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Enter rejection reason...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(StaffRequestModel request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primaryAccent,
                  child: Text(
                    '${request.staffFirstName[0]}${request.staffLastName[0]}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${request.staffFirstName} ${request.staffLastName}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        request.staffEmail,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(request.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    request.status.toString().split('.').last.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(request.status),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Role', request.staffRole.toString().split('.').last),
            _buildInfoRow('Qualifications', request.qualifications),
            _buildInfoRow('Experience', request.experience),
            if (request.message.isNotEmpty)
              _buildInfoRow('Message', request.message),
            _buildInfoRow('Requested', _formatDate(request.requestDate)),
            
            if (request.status == StaffRequestStatus.pending) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _rejectRequest(request),
                      icon: const Icon(Icons.close),
                      label: const Text('Reject'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _approveRequest(request),
                      icon: const Icon(Icons.check),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.actionButton,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(StaffRequestStatus status) {
    switch (status) {
      case StaffRequestStatus.pending:
        return Colors.orange;
      case StaffRequestStatus.approved:
        return AppColors.actionButton;
      case StaffRequestStatus.rejected:
        return Colors.red;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _approveJoinRequest(JoinRequestModel request) async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        // Validate that the user is the admin of the school
        final school = await _schoolService.getSchoolByAdminId(user.uid);
        if (school != null && school.id == request.schoolId) {
          await _joinRequestService.approveRequest(request.id, user.uid);
          await _loadRequests(); // Refresh the list
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Join request approved')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permission denied. You can only approve requests for your own school.')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error approving request: $e')),
      );
    }
  }

  Future<void> _rejectJoinRequest(JoinRequestModel request) async {
    final reason = await _showRejectDialog();
    if (reason != null && reason.isNotEmpty) {
      try {
        final user = _authService.currentUser;
        if (user != null) {
          // Validate that the user is the admin of the school
          final school = await _schoolService.getSchoolByAdminId(user.uid);
          if (school != null && school.id == request.schoolId) {
            await _joinRequestService.rejectRequest(request.id, user.uid, reason);
            await _loadRequests(); // Refresh the list
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Join request rejected')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Permission denied. You can only reject requests for your own school.')),
            );
          }
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error rejecting request: $e')),
        );
      }
    }
  }

  Widget _buildJoinRequestCard(JoinRequestModel request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.primaryAccent,
                  child: Text(
                    request.fullName.isNotEmpty ? request.fullName[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.fullName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getJoinRequestStatusColor(request.status),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          request.status.toString().split('.').last.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Email', request.userEmail),
            _buildInfoRow('Role', 'Staff'),
            _buildInfoRow('Request Type', 'Join Request (Signup)'),
            _buildInfoRow('Submitted', _formatDate(request.createdAt)),
            if (request.status == RequestStatus.pending) ...[
               SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _rejectJoinRequest(request),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _approveJoinRequest(request),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.actionButton,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Approve'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getJoinRequestStatusColor(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return Colors.orange;
      case RequestStatus.approved:
        return AppColors.actionButton;
      case RequestStatus.rejected:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Requests'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : (_staffRequests.isEmpty && _joinRequests.isEmpty)
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 64,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No staff requests yet',
                        style: TextStyle(
                          fontSize: 18,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Staff members will appear here when they request to join your school',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadRequests,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _staffRequests.length + _joinRequests.length,
                    itemBuilder: (context, index) {
                      if (index < _staffRequests.length) {
                        return _buildRequestCard(_staffRequests[index]);
                      } else {
                        return _buildJoinRequestCard(_joinRequests[index - _staffRequests.length]);
                      }
                    },
                  ),
                ),
    );
  }
}