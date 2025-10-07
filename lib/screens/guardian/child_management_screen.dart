import 'package:flutter/material.dart';
import '../../models/child_model.dart';
import '../../models/school_model.dart';
import '../../models/grade_model.dart';
import '../../models/class_model.dart';
import '../../services/child_service.dart';
import '../../services/school_service.dart';
import '../../services/grade_service.dart';
import '../../services/class_service.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';

class ChildManagementScreen extends StatefulWidget {
  const ChildManagementScreen({Key? key}) : super(key: key);

  @override
  State<ChildManagementScreen> createState() => _ChildManagementScreenState();
}

class _ChildManagementScreenState extends State<ChildManagementScreen> {
  final ChildService _childService = ChildService();
  final SchoolService _schoolService = SchoolService();
  final AuthService _authService = AuthService();
  
  List<ChildModel> _children = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChildren();
  }

  Future<void> _loadChildren() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final children = await _childService.getChildrenByParent(user.uid);
        setState(() {
          _children = children;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading children: $e')),
      );
    }
  }

  void _showAddChildDialog() {
    showDialog(
      context: context,
      builder: (context) => AddChildDialog(
        onChildAdded: () {
          _loadChildren();
        },
      ),
    );
  }

  void _showEditChildDialog(ChildModel child) {
    showDialog(
      context: context,
      builder: (context) => EditChildDialog(
        child: child,
        onChildUpdated: () {
          _loadChildren();
        },
      ),
    );
  }

  Future<void> _deleteChild(ChildModel child) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Child'),
        content: Text('Are you sure you want to remove ${child.fullName} from your children list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _childService.deleteChild(child.id);
        _loadChildren();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Child removed successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error removing child: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Children'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _children.isEmpty
              ? _buildEmptyState()
              : _buildChildrenList(),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddChildDialog,
        backgroundColor: AppColors.primaryAccent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.child_care,
            size: 80,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            'No Children Added',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your children to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showAddChildDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Child'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryAccent,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChildrenList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _children.length,
      itemBuilder: (context, index) {
        final child = _children[index];
        return _buildChildCard(child);
      },
    );
  }

  Widget _buildChildCard(ChildModel child) {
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
                  radius: 30,
                  child: child.profileImageUrl != null
                      ? ClipOval(
                          child: Image.network(
                            child.profileImageUrl!,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Text(
                          '${child.firstName[0]}${child.lastName[0]}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        child.fullName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${child.gradeDisplayName} • Age ${child.age}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditChildDialog(child);
                    } else if (value == 'delete') {
                      _deleteChild(child);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(Icons.school, 'School', 'Loading...'),
            if (child.allergies != null && child.allergies!.isNotEmpty)
              _buildInfoRow(Icons.warning, 'Allergies', child.allergies!),
            if (child.emergencyContact != null && child.emergencyContact!.isNotEmpty)
              _buildInfoRow(Icons.contact_phone, 'Emergency Contact', 
                  '${child.emergencyContact} (${child.emergencyContactPhone ?? 'No phone'})'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class AddChildDialog extends StatefulWidget {
  final VoidCallback onChildAdded;

  const AddChildDialog({Key? key, required this.onChildAdded}) : super(key: key);

  @override
  State<AddChildDialog> createState() => _AddChildDialogState();
}

class _AddChildDialogState extends State<AddChildDialog> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _medicalConditionsController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _pickupInstructionsController = TextEditingController();

  final ChildService _childService = ChildService();
  final SchoolService _schoolService = SchoolService();
  final AuthService _authService = AuthService();

  DateTime? _selectedDate;
  ChildGrade _selectedGrade = ChildGrade.kindergarten;
  SchoolModel? _selectedSchool;
  GradeModel? _selectedGradeModel;
  ClassModel? _selectedClass;
  List<SchoolModel> _schools = [];
  List<GradeModel> _grades = [];
  List<ClassModel> _classes = [];
  bool _isLoading = false;
  bool _isLoadingGrades = false;
  bool _isLoadingClasses = false;
  
  final GradeService _gradeService = GradeService();
  final ClassService _classService = ClassService();

  @override
  void initState() {
    super.initState();
    _loadSchools();
  }

  Future<void> _loadSchools() async {
    try {
      // For now, load all schools. In a real app, you might want to filter by province
      final schools = await _schoolService.searchSchools();
      setState(() {
        _schools = schools;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading schools: $e')),
      );
    }
  }
  
  Future<void> _loadGrades(String schoolId) async {
    setState(() {
      _isLoadingGrades = true;
    });
    
    try {
      final grades = await _gradeService.getGradesBySchool(schoolId);
      setState(() {
        _grades = grades;
        _isLoadingGrades = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingGrades = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading grades: $e')),
      );
    }
  }
  
  Future<void> _loadClasses(String gradeId) async {
    setState(() {
      _isLoadingClasses = true;
    });
    
    try {
      final classes = await _classService.getClassesByGrade(_selectedSchool!.id, gradeId);
      setState(() {
        _classes = classes;
        _isLoadingClasses = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingClasses = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading classes: $e')),
      );
    }
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 5)), // 5 years ago
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 18)), // 18 years ago
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _addChild() async {
    if (!_formKey.currentState!.validate() || _selectedDate == null || _selectedSchool == null || _selectedGradeModel == null || _selectedClass == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields including grade and class')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = _authService.currentUser;
      final userData = await _authService.getCurrentUserData();
      
      if (user != null && userData != null) {
        final child = ChildModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          dateOfBirth: _selectedDate!,
          grade: _selectedGrade,
          schoolId: _selectedSchool!.id,
          gradeId: _selectedGradeModel!.id,
          classId: _selectedClass!.id,
          parentId: user.uid,
          parentEmail: userData.email,
          allergies: _allergiesController.text.trim().isEmpty ? null : _allergiesController.text.trim(),
          medicalConditions: _medicalConditionsController.text.trim().isEmpty ? null : _medicalConditionsController.text.trim(),
          emergencyContact: _emergencyContactController.text.trim().isEmpty ? null : _emergencyContactController.text.trim(),
          emergencyContactPhone: _emergencyPhoneController.text.trim().isEmpty ? null : _emergencyPhoneController.text.trim(),
          pickupInstructions: _pickupInstructionsController.text.trim().isEmpty ? null : _pickupInstructionsController.text.trim(),
          enrollmentDate: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await _childService.addChild(child);
        
        // Update class student count
        await _classService.updateStudentCount(_selectedSchool!.id, _selectedClass!.id, _selectedClass!.currentStudents + 1);
        
        widget.onChildAdded();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Child added successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding child: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
          maxWidth: MediaQuery.of(context).size.width * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryAccent,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.child_care, color: Colors.white),
                  const SizedBox(width: 12),
                  const Text(
                    'Add Child',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Name fields
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _firstNameController,
                              decoration: const InputDecoration(
                                labelText: 'First Name *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'First name is required';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _lastNameController,
                              decoration: const InputDecoration(
                                labelText: 'Last Name *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Last name is required';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Date of birth
                      InkWell(
                        onTap: _selectDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date of Birth *',
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            _selectedDate != null
                                ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                                : 'Select date',
                            style: TextStyle(
                              color: _selectedDate != null ? Colors.black : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Grade
                      DropdownButtonFormField<ChildGrade>(
                        value: _selectedGrade,
                        decoration: const InputDecoration(
                          labelText: 'Grade *',
                          border: OutlineInputBorder(),
                        ),
                        items: ChildGrade.values.map((grade) => DropdownMenuItem(
                          value: grade,
                          child: Text(grade.toString().split('.').last),
                        )).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedGrade = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // School
                      DropdownButtonFormField<SchoolModel>(
                        value: _selectedSchool,
                        decoration: const InputDecoration(
                          labelText: 'School *',
                          border: OutlineInputBorder(),
                        ),
                        items: _schools.map((school) => DropdownMenuItem(
                          value: school,
                          child: Text(school.name),
                        )).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedSchool = value;
                            _selectedGradeModel = null;
                            _selectedClass = null;
                            _grades = [];
                            _classes = [];
                          });
                          if (value != null) {
                            _loadGrades(value.id);
                          }
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Please select a school';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Grade Selection
                      if (_selectedSchool != null) ...[
                        _isLoadingGrades
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            : DropdownButtonFormField<GradeModel>(
                                value: _selectedGradeModel,
                                decoration: const InputDecoration(
                                  labelText: 'Grade *',
                                  border: OutlineInputBorder(),
                                ),
                                items: _grades.map((grade) => DropdownMenuItem(
                                  value: grade,
                                  child: Text(grade.gradeName),
                                )).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedGradeModel = value;
                                    _selectedClass = null;
                                    _classes = [];
                                  });
                                  if (value != null) {
                                    _loadClasses(value.id);
                                  }
                                },
                                validator: (value) {
                                  if (value == null) {
                                    return 'Please select a grade';
                                  }
                                  return null;
                                },
                              ),
                        const SizedBox(height: 16),
                      ],
                      
                      // Optional fields
                      
                      // Class Selection
                      if (_selectedGradeModel != null) ...[
                        _isLoadingClasses
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            : DropdownButtonFormField<ClassModel>(
                                value: _selectedClass,
                                decoration: const InputDecoration(
                                  labelText: 'Class *',
                                  border: OutlineInputBorder(),
                                ),
                                items: _classes.map((classModel) => DropdownMenuItem(
                                  value: classModel,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(classModel.className),
                                      if (classModel.teacherId != null)
                                        Text(
                                          'Teacher: Loading...',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      Text(
                                        '${classModel.currentStudents}/${classModel.maxStudents} students',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                )).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedClass = value;
                                  });
                                },
                                validator: (value) {
                                  if (value == null) {
                                    return 'Please select a class';
                                  }
                                  return null;
                                },
                              ),
                        const SizedBox(height: 16),
                      ],
                      
                      // Optional fields
                      TextFormField(
                        controller: _allergiesController,
                        decoration: const InputDecoration(
                          labelText: 'Allergies',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _medicalConditionsController,
                        decoration: const InputDecoration(
                          labelText: 'Medical Conditions',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _emergencyContactController,
                              decoration: const InputDecoration(
                                labelText: 'Emergency Contact',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _emergencyPhoneController,
                              decoration: const InputDecoration(
                                labelText: 'Emergency Phone',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.phone,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _pickupInstructionsController,
                        decoration: const InputDecoration(
                          labelText: 'Pickup Instructions',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Actions
            Container(
              padding: const EdgeInsets.all(20),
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
                      onPressed: _isLoading ? null : _addChild,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryAccent,
                        foregroundColor: Colors.white,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('Add Child'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EditChildDialog extends StatefulWidget {
  final ChildModel child;
  final VoidCallback onChildUpdated;

  const EditChildDialog({
    Key? key,
    required this.child,
    required this.onChildUpdated,
  }) : super(key: key);

  @override
  State<EditChildDialog> createState() => _EditChildDialogState();
}

class _EditChildDialogState extends State<EditChildDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _allergiesController;
  late TextEditingController _medicalConditionsController;
  late TextEditingController _emergencyContactController;
  late TextEditingController _emergencyPhoneController;
  late TextEditingController _pickupInstructionsController;

  final ChildService _childService = ChildService();

  late DateTime _selectedDate;
  late ChildGrade _selectedGrade;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.child.firstName);
    _lastNameController = TextEditingController(text: widget.child.lastName);
    _allergiesController = TextEditingController(text: widget.child.allergies ?? '');
    _medicalConditionsController = TextEditingController(text: widget.child.medicalConditions ?? '');
    _emergencyContactController = TextEditingController(text: widget.child.emergencyContact ?? '');
    _emergencyPhoneController = TextEditingController(text: widget.child.emergencyContactPhone ?? '');
    _pickupInstructionsController = TextEditingController(text: widget.child.pickupInstructions ?? '');
    
    _selectedDate = widget.child.dateOfBirth;
    _selectedGrade = widget.child.grade;
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _updateChild() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedChild = widget.child.copyWith(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        dateOfBirth: _selectedDate,
        grade: _selectedGrade,
        allergies: _allergiesController.text.trim().isEmpty ? null : _allergiesController.text.trim(),
        medicalConditions: _medicalConditionsController.text.trim().isEmpty ? null : _medicalConditionsController.text.trim(),
        emergencyContact: _emergencyContactController.text.trim().isEmpty ? null : _emergencyContactController.text.trim(),
        emergencyContactPhone: _emergencyPhoneController.text.trim().isEmpty ? null : _emergencyPhoneController.text.trim(),
        pickupInstructions: _pickupInstructionsController.text.trim().isEmpty ? null : _pickupInstructionsController.text.trim(),
        updatedAt: DateTime.now(),
      );

      await _childService.updateChild(updatedChild);
      widget.onChildUpdated();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Child updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating child: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
          maxWidth: MediaQuery.of(context).size.width * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryAccent,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.edit, color: Colors.white),
                  const SizedBox(width: 12),
                  const Text(
                    'Edit Child',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Name fields
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _firstNameController,
                              decoration: const InputDecoration(
                                labelText: 'First Name *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'First name is required';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _lastNameController,
                              decoration: const InputDecoration(
                                labelText: 'Last Name *',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Last name is required';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Date of birth
                      InkWell(
                        onTap: _selectDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Date of Birth *',
                            border: OutlineInputBorder(),
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Grade
                      DropdownButtonFormField<ChildGrade>(
                        value: _selectedGrade,
                        decoration: const InputDecoration(
                          labelText: 'Grade *',
                          border: OutlineInputBorder(),
                        ),
                        items: ChildGrade.values.map((grade) => DropdownMenuItem(
                          value: grade,
                          child: Text(grade.toString().split('.').last),
                        )).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedGrade = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Optional fields
                      TextFormField(
                        controller: _allergiesController,
                        decoration: const InputDecoration(
                          labelText: 'Allergies',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _medicalConditionsController,
                        decoration: const InputDecoration(
                          labelText: 'Medical Conditions',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _emergencyContactController,
                              decoration: const InputDecoration(
                                labelText: 'Emergency Contact',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _emergencyPhoneController,
                              decoration: const InputDecoration(
                                labelText: 'Emergency Phone',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.phone,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _pickupInstructionsController,
                        decoration: const InputDecoration(
                          labelText: 'Pickup Instructions',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Actions
            Container(
              padding: const EdgeInsets.all(20),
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
                      onPressed: _isLoading ? null : _updateChild,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryAccent,
                        foregroundColor: Colors.white,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('Update'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}