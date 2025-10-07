import 'package:flutter/material.dart';
import '../../models/school_model.dart';
import '../../models/grade_model.dart';
import '../../services/grade_service.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import 'class_management_screen.dart';

class GradeManagementScreen extends StatefulWidget {
  final SchoolModel school;
  
  const GradeManagementScreen({
    Key? key,
    required this.school,
  }) : super(key: key);

  @override
  State<GradeManagementScreen> createState() => _GradeManagementScreenState();
}

class _GradeManagementScreenState extends State<GradeManagementScreen> {
  final GradeService _gradeService = GradeService();
  List<GradeModel> _grades = [];
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadGrades();
  }
  
  Future<void> _loadGrades() async {
    try {
      final grades = await _gradeService.getGradesBySchool(widget.school.id);
      setState(() {
        _grades = grades;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackBar('Failed to load grades: $e');
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.school.name} - Grades'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddGradeDialog(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildGradesList(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddGradeDialog(),
        backgroundColor: AppColors.primaryAccent,
        icon: const Icon(Icons.add),
        label: const Text('Add Grade'),
      ),
    );
  }
  
  Widget _buildGradesList() {
    if (_grades.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.school_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No grades found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add grades to organize your school structure',
              style: TextStyle(color: Colors.grey[500]),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _showAddGradeDialog(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryAccent,
              ),
              child: const Text('Add First Grade'),
            ),
          ],
        ),
      );
    }
    
    return RefreshIndicator(
      onRefresh: _loadGrades,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _grades.length,
        itemBuilder: (context, index) {
          final grade = _grades[index];
          return _buildGradeCard(grade);
        },
      ),
    );
  }
  
  Widget _buildGradeCard(GradeModel grade) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryAccent,
          child: Text(
            grade.gradeLevel.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          grade.gradeName,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Level ${grade.gradeLevel} • ${_getSchoolTypeDisplayName(grade.schoolType)}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Text(
              'Created: ${_formatDate(grade.createdAt)}',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'manage_classes':
                _navigateToClassManagement(grade);
                break;
              case 'edit':
                _showEditGradeDialog(grade);
                break;
              case 'delete':
                _showDeleteConfirmation(grade);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'manage_classes',
              child: ListTile(
                leading: Icon(Icons.class_),
                title: Text('Manage Classes'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'edit',
              child: ListTile(
                leading: Icon(Icons.edit),
                title: Text('Edit Grade'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text('Delete Grade', style: TextStyle(color: Colors.red)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
        onTap: () => _navigateToClassManagement(grade),
      ),
    );
  }
  
  void _navigateToClassManagement(GradeModel grade) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ClassManagementScreen(
          school: widget.school,
          grade: grade,
        ),
      ),
    );
  }
  
  void _showAddGradeDialog() {
    showDialog(
      context: context,
      builder: (context) => _GradeDialog(
        school: widget.school,
        onGradeAdded: _loadGrades,
      ),
    );
  }
  
  void _showEditGradeDialog(GradeModel grade) {
    showDialog(
      context: context,
      builder: (context) => _GradeDialog(
        school: widget.school,
        grade: grade,
        onGradeAdded: _loadGrades,
      ),
    );
  }
  
  void _showDeleteConfirmation(GradeModel grade) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Grade'),
        content: Text(
          'Are you sure you want to delete ${grade.gradeName}? This action cannot be undone and will also delete all classes in this grade.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _deleteGrade(grade);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
  
  Future<void> _deleteGrade(GradeModel grade) async {
    try {
      await _gradeService.deleteGrade(widget.school.id, grade.id);
      _showSnackBar('Grade deleted successfully');
      _loadGrades();
    } catch (e) {
      _showSnackBar('Failed to delete grade: $e');
    }
  }
  
  String _getSchoolTypeDisplayName(SchoolType type) {
    switch (type) {
      case SchoolType.primary:
        return 'Primary';
      case SchoolType.secondary:
        return 'Secondary';
      case SchoolType.combined:
        return 'Combined';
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

class _GradeDialog extends StatefulWidget {
  final SchoolModel school;
  final GradeModel? grade;
  final VoidCallback onGradeAdded;
  
  const _GradeDialog({
    required this.school,
    this.grade,
    required this.onGradeAdded,
  });
  
  @override
  State<_GradeDialog> createState() => _GradeDialogState();
}

class _GradeDialogState extends State<_GradeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _gradeNameController = TextEditingController();
  final _gradeLevelController = TextEditingController();
  final GradeService _gradeService = GradeService();
  final AuthService _authService = AuthService();
  
  SchoolType? _selectedSchoolType;
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    if (widget.grade != null) {
      _gradeNameController.text = widget.grade!.gradeName;
      _gradeLevelController.text = widget.grade!.gradeLevel.toString();
      _selectedSchoolType = widget.grade!.schoolType;
    } else {
      _selectedSchoolType = widget.school.schoolType;
    }
  }
  
  @override
  void dispose() {
    _gradeNameController.dispose();
    _gradeLevelController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.grade == null ? 'Add Grade' : 'Edit Grade'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _gradeNameController,
              decoration: const InputDecoration(
                labelText: 'Grade Name',
                hintText: 'e.g., Grade 1, Form 1',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a grade name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _gradeLevelController,
              decoration: const InputDecoration(
                labelText: 'Grade Level',
                hintText: 'e.g., 1, 2, 3',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a grade level';
                }
                if (int.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<SchoolType>(
              value: _selectedSchoolType,
              decoration: const InputDecoration(
                labelText: 'School Type',
                border: OutlineInputBorder(),
              ),
              items: SchoolType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(_getSchoolTypeDisplayName(type)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedSchoolType = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select a school type';
                }
                return null;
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
          onPressed: _isLoading ? null : _saveGrade,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryAccent,
          ),
          child: Text(_isLoading ? 'Saving...' : (widget.grade == null ? 'Add' : 'Update')),
        ),
      ],
    );
  }
  
  Future<void> _saveGrade() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final gradeLevel = int.parse(_gradeLevelController.text);
      
      if (widget.grade == null) {
        // Create new grade
        final currentUser = _authService.currentUser;
        if (currentUser == null) {
          throw Exception('User not authenticated');
        }
        
        final newGrade = GradeModel(
          id: '', // Will be set by Firestore
          schoolId: widget.school.id,
          gradeName: _gradeNameController.text.trim(),
          gradeLevel: gradeLevel,
          schoolType: _selectedSchoolType!,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          createdBy: currentUser.uid,
        );
        
        await _gradeService.createGrade(newGrade);
      } else {
        // Update existing grade
        final updatedGrade = widget.grade!.copyWith(
          gradeName: _gradeNameController.text.trim(),
          gradeLevel: gradeLevel,
          schoolType: _selectedSchoolType!,
          updatedAt: DateTime.now(),
        );
        
        await _gradeService.updateGrade(updatedGrade);
      }
      
      Navigator.of(context).pop();
      widget.onGradeAdded();
      
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save grade: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  String _getSchoolTypeDisplayName(SchoolType type) {
    switch (type) {
      case SchoolType.primary:
        return 'Primary';
      case SchoolType.secondary:
        return 'Secondary';
      case SchoolType.combined:
        return 'Combined';
    }
  }
}