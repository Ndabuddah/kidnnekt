import 'package:flutter/material.dart';
import '../../models/school_model.dart';
import '../../models/grade_model.dart';
import '../../models/class_model.dart';
import '../../models/user_model.dart';
import '../../services/class_service.dart';
import '../../services/user_service.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';


class ClassManagementScreen extends StatefulWidget {
  final SchoolModel school;
  final GradeModel grade;
  
  const ClassManagementScreen({
    Key? key,
    required this.school,
    required this.grade,
  }) : super(key: key);

  @override
  State<ClassManagementScreen> createState() => _ClassManagementScreenState();
}

class _ClassManagementScreenState extends State<ClassManagementScreen> {
  final ClassService _classService = ClassService();
  final UserService _userService = UserService();
  final AuthService _authService = AuthService();
  
  List<ClassModel> _classes = [];
  List<UserModel> _teachers = [];
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  Future<void> _loadData() async {
    try {
      final classes = await _classService.getClassesByGrade(widget.school.id, widget.grade.id);
      final teachers = await _userService.getTeachersBySchool(widget.school.id);
      
      setState(() {
        _classes = classes;
        _teachers = teachers;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackBar('Failed to load data: $e');
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.grade.gradeName} - Classes'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddClassDialog(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildClassesList(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddClassDialog(),
        backgroundColor: AppColors.primaryAccent,
        icon: const Icon(Icons.add),
        label: const Text('Add Class'),
      ),
    );
  }
  
  Widget _buildClassesList() {
    if (_classes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.class_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No classes found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add classes for ${widget.grade.gradeName}',
              style: TextStyle(color: Colors.grey[500]),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _showAddClassDialog(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Add First Class'),
            ),
          ],
        ),
      );
    }
    
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _classes.length,
        itemBuilder: (context, index) {
          final classModel = _classes[index];
          return _buildClassCard(classModel);
        },
      ),
    );
  }
  
  Widget _buildClassCard(ClassModel classModel) {
    final teacher = _teachers.firstWhere(
      (t) => t.id == classModel.teacherId,
      orElse: () => UserModel(
        id: '',
        email: '',
        firstName: 'Unassigned',
        lastName: '',
        role: UserRole.staff,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    
    final capacityPercentage = classModel.maxStudents > 0 
        ? (classModel.currentStudents / classModel.maxStudents) * 100
        : 0.0;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        classModel.className,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Teacher: ${teacher.firstName} ${teacher.lastName}',
                        style: TextStyle(
                          color: classModel.teacherId?.isEmpty ?? true 
                              ? Colors.orange[700] 
                              : Colors.grey[600],
                          fontWeight: classModel.teacherId?.isEmpty ?? true 
                              ? FontWeight.w500 
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        _showEditClassDialog(classModel);
                        break;
                      case 'assign_teacher':
                        _showAssignTeacherDialog(classModel);
                        break;
                      case 'delete':
                        _showDeleteConfirmation(classModel);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit),
                        title: Text('Edit Class'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'assign_teacher',
                      child: ListTile(
                        leading: Icon(Icons.person_add),
                        title: Text('Assign Teacher'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete, color: Colors.red),
                        title: Text('Delete Class', style: TextStyle(color: Colors.red)),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Students: ${classModel.currentStudents}/${classModel.maxStudents}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: capacityPercentage / 100,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          capacityPercentage >= 90 
                              ? Colors.red 
                              : capacityPercentage >= 75 
                                  ? Colors.orange 
                                  : AppColors.primaryAccent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(classModel).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _getStatusColor(classModel).withOpacity(0.3)),
                  ),
                  child: Text(
                    _getStatusText(classModel),
                    style: TextStyle(
                      color: _getStatusColor(classModel),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Created: ${_formatDate(classModel.createdAt)}',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Color _getStatusColor(ClassModel classModel) {
    if (classModel.teacherId?.isEmpty ?? true) {
      return Colors.orange;
    }
    if (classModel.currentStudents >= classModel.maxStudents) {
      return Colors.red;
    }
    return Colors.green;
  }
  
  String _getStatusText(ClassModel classModel) {
    if (classModel.teacherId?.isEmpty ?? true) {
      return 'No Teacher';
    }
    if (classModel.currentStudents >= classModel.maxStudents) {
      return 'Full';
    }
    return 'Available';
  }
  
  void _showAddClassDialog() {
    showDialog(
      context: context,
      builder: (context) => _ClassDialog(
        school: widget.school,
        grade: widget.grade,
        teachers: _teachers,
        onClassAdded: _loadData,
      ),
    );
  }
  
  void _showEditClassDialog(ClassModel classModel) {
    showDialog(
      context: context,
      builder: (context) => _ClassDialog(
        school: widget.school,
        grade: widget.grade,
        classModel: classModel,
        teachers: _teachers,
        onClassAdded: _loadData,
      ),
    );
  }
  
  void _showAssignTeacherDialog(ClassModel classModel) {
    showDialog(
      context: context,
      builder: (context) => _TeacherAssignmentDialog(
        classModel: classModel,
        teachers: _teachers,
        onTeacherAssigned: _loadData,
      ),
    );
  }
  
  void _showDeleteConfirmation(ClassModel classModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Class'),
        content: Text(
          'Are you sure you want to delete ${classModel.className}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _deleteClass(classModel);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
  
  Future<void> _deleteClass(ClassModel classModel) async {
    try {
      await _classService.deleteClass(widget.school.id, classModel.id);
      _showSnackBar('Class deleted successfully');
      _loadData();
    } catch (e) {
      _showSnackBar('Failed to delete class: $e');
    }
  }
  
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
  
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _ClassDialog extends StatefulWidget {
  final SchoolModel school;
  final GradeModel grade;
  final ClassModel? classModel;
  final List<UserModel> teachers;
  final VoidCallback onClassAdded;
  
  const _ClassDialog({
    required this.school,
    required this.grade,
    this.classModel,
    required this.teachers,
    required this.onClassAdded,
  });
  
  @override
  State<_ClassDialog> createState() => _ClassDialogState();
}

class _ClassDialogState extends State<_ClassDialog> {
  final _formKey = GlobalKey<FormState>();
  final _classNameController = TextEditingController();
  final _maxStudentsController = TextEditingController();
  final ClassService _classService = ClassService();
  final AuthService _authService = AuthService();
  
  String? _selectedTeacherId;
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    if (widget.classModel != null) {
      _classNameController.text = widget.classModel!.className;
      _maxStudentsController.text = widget.classModel!.maxStudents.toString();
      _selectedTeacherId = widget.classModel!.teacherId;
    } else {
      _maxStudentsController.text = '30'; // Default max students
    }
  }
  
  @override
  void dispose() {
    _classNameController.dispose();
    _maxStudentsController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.classModel == null ? 'Add Class' : 'Edit Class'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _classNameController,
              decoration: const InputDecoration(
                labelText: 'Class Name',
                hintText: 'e.g., A, B, Blue, Red',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a class name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _maxStudentsController,
              decoration: const InputDecoration(
                labelText: 'Maximum Students',
                hintText: 'e.g., 30',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter maximum students';
                }
                final number = int.tryParse(value);
                if (number == null || number <= 0) {
                  return 'Please enter a valid positive number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedTeacherId,
              decoration: const InputDecoration(
                labelText: 'Assign Teacher (Optional)',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String>(
                  value: null,
                  child: Text('No teacher assigned'),
                ),
                ...widget.teachers.map((teacher) {
                  return DropdownMenuItem<String>(
                    value: teacher.id,
                    child: Text('${teacher.firstName} ${teacher.lastName}'),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedTeacherId = value;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveClass,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryAccent,
            foregroundColor: Colors.white,
          ),
          child: Text(_isLoading ? 'Saving...' : (widget.classModel == null ? 'Add' : 'Update')),
        ),
      ],
    );
  }
  
  Future<void> _saveClass() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final maxStudents = int.parse(_maxStudentsController.text);
      
      if (widget.classModel == null) {
        // Create new class
        final currentUser = _authService.currentUser;
        if (currentUser == null) {
          throw Exception('User not authenticated');
        }
        
        final newClass = ClassModel(
          id: '', // Will be set by Firestore
          schoolId: widget.school.id,
          gradeId: widget.grade.id,
          className: _classNameController.text.trim(),
          teacherId: _selectedTeacherId,
          maxStudents: maxStudents,
          currentStudents: 0,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          createdBy: currentUser.uid,
        );
        
        await _classService.createClass(newClass);
      } else {
        // Update existing class
        final updatedClass = widget.classModel!.copyWith(
          className: _classNameController.text.trim(),
          teacherId: _selectedTeacherId,
          maxStudents: maxStudents,
          updatedAt: DateTime.now(),
        );
        
        await _classService.updateClass(updatedClass);
      }
      
      Navigator.of(context).pop();
      widget.onClassAdded();
      
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save class: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

class _TeacherAssignmentDialog extends StatefulWidget {
  final ClassModel classModel;
  final List<UserModel> teachers;
  final VoidCallback onTeacherAssigned;
  
  const _TeacherAssignmentDialog({
    required this.classModel,
    required this.teachers,
    required this.onTeacherAssigned,
  });
  
  @override
  State<_TeacherAssignmentDialog> createState() => _TeacherAssignmentDialogState();
}

class _TeacherAssignmentDialogState extends State<_TeacherAssignmentDialog> {
  final ClassService _classService = ClassService();
  String? _selectedTeacherId;
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    _selectedTeacherId = widget.classModel.teacherId;
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Assign Teacher to ${widget.classModel.className}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            value: _selectedTeacherId,
            decoration: const InputDecoration(
              labelText: 'Select Teacher',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem<String>(
                value: null,
                child: Text('Remove current teacher'),
              ),
              ...widget.teachers.map((teacher) {
                return DropdownMenuItem<String>(
                  value: teacher.id,
                  child: Text('${teacher.firstName} ${teacher.lastName}'),
                );
              }),
            ],
            onChanged: (value) {
              setState(() {
                _selectedTeacherId = value;
              });
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _assignTeacher,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryAccent,
          ),
          child: Text(_isLoading ? 'Assigning...' : 'Assign'),
        ),
      ],
    );
  }
  
  Future<void> _assignTeacher() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      if (_selectedTeacherId == null) {
        await _classService.removeTeacher(widget.classModel.schoolId, widget.classModel.id);
      } else {
        await _classService.assignTeacher(
          widget.classModel.schoolId,
          widget.classModel.id,
          _selectedTeacherId!,
        );
      }
      
      Navigator.of(context).pop();
      widget.onTeacherAssigned();
      
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to assign teacher: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}