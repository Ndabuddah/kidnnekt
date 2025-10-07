import 'package:flutter/material.dart';
import '../models/absence_model.dart';
import '../models/child_model.dart';
import '../services/absence_service.dart';
import '../theme/widget_theme_helper.dart';
import '../services/child_service.dart';

class TeacherAbsenceDashboard extends StatefulWidget {
  final String teacherId;
  final String schoolId;

  const TeacherAbsenceDashboard({
    super.key,
    required this.teacherId,
    required this.schoolId,
  });

  @override
  State<TeacherAbsenceDashboard> createState() => _TeacherAbsenceDashboardState();
}

class _TeacherAbsenceDashboardState extends State<TeacherAbsenceDashboard> {
  final AbsenceService _absenceService = AbsenceService();
  final ChildService _childService = ChildService();
  
  List<AbsenceModel> _absences = [];
  List<ChildModel> _students = [];
  bool _isLoading = true;
  String _selectedFilter = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      // Load students for this teacher
      final students = await _childService.getChildrenBySchool(widget.schoolId);
      
      // Load absences for the teacher (using stream and converting to list)
      final absenceStream = _absenceService.getTeacherPendingAbsences(widget.teacherId);
      final absences = await absenceStream.first;
      
      setState(() {
        _students = students;
        _absences = absences;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<AbsenceModel> get _filteredAbsences {
    var filtered = _absences.where((absence) {
      // Filter by status
      bool statusMatch = true;
      switch (_selectedFilter) {
        case 'pending':
          statusMatch = absence.isPending;
          break;
        case 'approved':
          statusMatch = absence.status == AbsenceStatus.approved;
          break;
        case 'rejected':
          statusMatch = absence.isRejected;
          break;
        case 'all':
        default:
          statusMatch = true;
      }

      // Filter by search query
      bool searchMatch = true;
      if (_searchQuery.isNotEmpty) {
        final student = _students.firstWhere(
          (s) => s.id == absence.childId,
          orElse: () => ChildModel(
            id: '',
            firstName: 'Unknown',
            lastName: 'Student',
            parentId: '',
            schoolId: '',
            grade: ChildGrade.grade1,
            dateOfBirth: DateTime.now(),
            parentEmail: '',
            enrollmentDate: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
        searchMatch = student.fullName.toLowerCase().contains(_searchQuery.toLowerCase());
      }

      return statusMatch && searchMatch;
    }).toList();

    // Sort by creation date (newest first)
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }

  Future<void> _updateAbsenceStatus(AbsenceModel absence, AbsenceStatus newStatus) async {
    try {
      await _absenceService.updateAbsenceStatus(
        absenceId: absence.id,
        status: newStatus,
        approvedBy: widget.teacherId,
      );
      
      // Refresh data
      await _loadData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Absence ${newStatus.name} successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating absence: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Absences'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header with stats
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade600,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Total',
                        _absences.length.toString(),
                        Icons.list_alt,
                        Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Pending',
                        _absences.where((a) => a.isPending).length.toString(),
                        Icons.pending,
                        Colors.orange.shade100,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Approved',
                        _absences.where((a) => a.status == AbsenceStatus.approved).length.toString(),
                        Icons.check_circle,
                        Colors.green.shade100,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Search and filter
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search bar
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by student name...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                ),
                const SizedBox(height: 12),

                // Filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('All', 'all'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Pending', 'pending'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Approved', 'approved'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Rejected', 'rejected'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Absence list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredAbsences.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inbox,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No absences found',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Absence reports will appear here',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredAbsences.length,
                          itemBuilder: (context, index) {
                            final absence = _filteredAbsences[index];
                            final student = _students.firstWhere(
                              (s) => s.id == absence.childId,
                              orElse: () => ChildModel(
                                id: '',
                                firstName: 'Unknown',
                                lastName: 'Student',
                                parentId: '',
                                schoolId: '',
                                grade: ChildGrade.grade1,
                                dateOfBirth: DateTime.now(),
                                parentEmail: '',
                                enrollmentDate: DateTime.now(),
                                updatedAt: DateTime.now(),
                              ),
                            );
                            
                            return _buildAbsenceCard(absence, student);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 24,
            color: color == Colors.white ? Colors.blue.shade600 : Colors.blue.shade600,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color == Colors.white ? Colors.blue.shade600 : Colors.blue.shade600,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color == Colors.white ? Colors.blue.shade600 : Colors.blue.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _selectedFilter = value);
      },
      selectedColor: Colors.blue.shade100,
      checkmarkColor: Colors.blue.shade600,
    );
  }

  Widget _buildAbsenceCard(AbsenceModel absence, ChildModel student) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: WidgetThemeHelper.cardDecoration(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: _getStatusColor(absence.status),
                  child: Text(
                    student.firstName.isNotEmpty ? student.firstName[0].toUpperCase() : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.fullName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        student.gradeDisplayName,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                WidgetThemeHelper.statusChip(absence.status.toString().split('.').last, isSmall: true),
              ],
            ),
            const SizedBox(height: 12),

            // Absence details
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  _formatDateRange(absence.startDate, absence.endDate),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  '${absence.durationInDays} day${absence.durationInDays != 1 ? 's' : ''}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                Icon(Icons.category, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  _getAbsenceTypeLabel(absence.type),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Reason
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                absence.reason,
                style: const TextStyle(fontSize: 14),
              ),
            ),

            // Action buttons for pending absences
            if (absence.isPending) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _updateAbsenceStatus(absence, AbsenceStatus.approved),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Approve'),
                      style: WidgetThemeHelper.primaryButtonStyle(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _updateAbsenceStatus(absence, AbsenceStatus.rejected),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Reject'),
                      style: WidgetThemeHelper.dangerButtonStyle(),
                    ),
                  ),
                ],
              ),
            ],

            // Approval info for processed absences
            if (!absence.isPending && absence.approvedBy != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: absence.status == AbsenceStatus.approved 
                      ? Colors.green.shade50 
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: absence.status == AbsenceStatus.approved 
                        ? Colors.green.shade200 
                        : Colors.red.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      absence.status == AbsenceStatus.approved 
                          ? Icons.check_circle 
                          : Icons.cancel,
                      size: 16,
                      color: absence.status == AbsenceStatus.approved 
                          ? Colors.green.shade600 
                          : Colors.red.shade600,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${_getStatusText(absence.status)} on ${_formatDate(absence.approvedAt!)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: absence.status == AbsenceStatus.approved 
                              ? Colors.green.shade700 
                              : Colors.red.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(AbsenceStatus status) {
    switch (status) {
      case AbsenceStatus.pending:
        return Colors.orange;
      case AbsenceStatus.approved:
        return Colors.green;
      case AbsenceStatus.rejected:
        return Colors.red;
    }
  }

  String _getStatusText(AbsenceStatus status) {
    switch (status) {
      case AbsenceStatus.pending:
        return 'Pending';
      case AbsenceStatus.approved:
        return 'Approved';
      case AbsenceStatus.rejected:
        return 'Rejected';
    }
  }

  String _getAbsenceTypeLabel(AbsenceType type) {
    switch (type) {
      case AbsenceType.sick:
        return 'Sick Leave';
      case AbsenceType.medical:
        return 'Medical Appointment';
      case AbsenceType.family:
        return 'Family Emergency';
      case AbsenceType.vacation:
        return 'Vacation/Holiday';
      case AbsenceType.other:
        return 'Other';
    }
  }

  String _formatDateRange(DateTime start, DateTime end) {
    if (start.day == end.day && start.month == end.month && start.year == end.year) {
      return '${start.day}/${start.month}/${start.year}';
    }
    return '${start.day}/${start.month}/${start.year} - ${end.day}/${end.month}/${end.year}';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}