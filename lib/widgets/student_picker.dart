import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/child_model.dart';

class StudentPicker extends StatefulWidget {
  final String schoolId;
  final List<String> initialSelectedStudents;
  final Function(List<String>) onSelectionChanged;
  final String? filterByGrade;
  final bool allowMultipleSelection;

  const StudentPicker({
    super.key,
    required this.schoolId,
    this.initialSelectedStudents = const [],
    required this.onSelectionChanged,
    this.filterByGrade,
    this.allowMultipleSelection = true,
  });

  @override
  State<StudentPicker> createState() => _StudentPickerState();
}

class _StudentPickerState extends State<StudentPicker> {
  List<ChildModel> _students = [];
  List<ChildModel> _filteredStudents = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String? _selectedGrade;
  List<String> _availableGrades = [];

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    try {
      setState(() => _isLoading = true);

      Query query = FirebaseFirestore.instance
          .collection('children')
          .where('schoolId', isEqualTo: widget.schoolId)
          .where('isActive', isEqualTo: true);

      if (widget.filterByGrade != null) {
        // Convert string grade to ChildGrade enum
        final gradeEnum = _stringToChildGrade(widget.filterByGrade!);
        if (gradeEnum != null) {
          query = query.where('grade', isEqualTo: gradeEnum.toString().split('.').last);
        }
      }

      final snapshot = await query.get();
      final students = snapshot.docs
          .map((doc) => ChildModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      // Sort students by grade and name
      students.sort((a, b) {
        final gradeComparison = a.grade.index.compareTo(b.grade.index);
        if (gradeComparison != 0) return gradeComparison;
        return a.fullName.compareTo(b.fullName);
      });

      // Extract available grades
      final grades = students
          .map((s) => s.gradeDisplayName)
          .toSet()
          .toList();
      grades.sort();

      setState(() {
        _students = students;
        _availableGrades = grades;
        _selectedGrade = widget.filterByGrade;
        _isLoading = false;
      });

      _filterStudents();
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading students: $e')),
        );
      }
    }
  }

  ChildGrade? _stringToChildGrade(String gradeString) {
    try {
      return ChildGrade.values.firstWhere(
        (grade) => grade.toString().split('.').last == gradeString.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  void _filterStudents() {
    List<ChildModel> filtered = _students;

    // Filter by grade
    if (_selectedGrade != null && _selectedGrade!.isNotEmpty) {
      filtered = filtered.where((s) => s.gradeDisplayName == _selectedGrade).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((s) =>
          s.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          s.gradeDisplayName.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }

    setState(() {
      _filteredStudents = filtered;
    });
  }

  void _toggleStudent(String studentId) {
    final selectedIds = List<String>.from(widget.initialSelectedStudents);
    
    if (widget.allowMultipleSelection) {
      if (selectedIds.contains(studentId)) {
        selectedIds.remove(studentId);
      } else {
        selectedIds.add(studentId);
      }
    } else {
      selectedIds.clear();
      selectedIds.add(studentId);
    }
    
    widget.onSelectionChanged(selectedIds);
  }

  void _selectAll() {
    if (widget.allowMultipleSelection) {
      final allIds = _filteredStudents.map((s) => s.id).toList();
      widget.onSelectionChanged(allIds);
    }
  }

  void _clearAll() {
    widget.onSelectionChanged([]);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Select Students',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),

          // Search and filters
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search bar
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search students...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                    _filterStudents();
                  },
                ),
                
                const SizedBox(height: 12),
                
                // Grade filter and action buttons
                Row(
                  children: [
                    // Grade filter
                    if (widget.filterByGrade == null) ...[
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedGrade,
                          decoration: InputDecoration(
                            labelText: 'Filter by Grade',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('All Grades'),
                            ),
                            ..._availableGrades.map((grade) => DropdownMenuItem(
                              value: grade,
                              child: Text(grade),
                            )),
                          ],
                          onChanged: (value) {
                            setState(() => _selectedGrade = value);
                            _filterStudents();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    
                    // Action buttons
                    ElevatedButton.icon(
                      onPressed: _selectAll,
                      icon: const Icon(Icons.select_all, size: 16),
                      label: const Text('All'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _clearAll,
                      icon: const Icon(Icons.clear_all, size: 16),
                      label: const Text('Clear'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Selection summary
          if (widget.initialSelectedStudents.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '${widget.initialSelectedStudents.length} student(s) selected',
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 8),

          // Students list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredStudents.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.school_outlined,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No students found',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Try adjusting your search or filter criteria',
                              style: TextStyle(
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredStudents.length,
                        itemBuilder: (context, index) {
                          final student = _filteredStudents[index];
                          final isSelected = widget.initialSelectedStudents.contains(student.id);

                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            elevation: isSelected ? 4 : 1,
                            color: isSelected ? Colors.blue.shade50 : null,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isSelected 
                                    ? Colors.blue.shade600 
                                    : Colors.grey.shade300,
                                child: isSelected
                                    ? const Icon(Icons.check, color: Colors.white)
                                    : Text(
                                        student.fullName.isNotEmpty 
                                            ? student.fullName[0].toUpperCase() 
                                            : 'S',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                              title: Text(
                                student.fullName,
                                style: TextStyle(
                                  fontWeight: isSelected 
                                      ? FontWeight.bold 
                                      : FontWeight.normal,
                                ),
                              ),
                              subtitle: Text(student.gradeDisplayName),
                              trailing: widget.allowMultipleSelection
                                  ? (isSelected
                                      ? Icon(
                                          Icons.check_circle,
                                          color: Colors.blue.shade600,
                                        )
                                      : const Icon(
                                          Icons.radio_button_unchecked,
                                          color: Colors.grey,
                                        ))
                                  : (isSelected
                                      ? Icon(
                                          Icons.radio_button_checked,
                                          color: Colors.blue.shade600,
                                        )
                                      : const Icon(
                                          Icons.radio_button_unchecked,
                                          color: Colors.grey,
                                        )),
                              onTap: () => _toggleStudent(student.id),
                            ),
                          );
                        },
                      ),
          ),

          // Bottom action bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade600,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      'Done (${widget.initialSelectedStudents.length})',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}