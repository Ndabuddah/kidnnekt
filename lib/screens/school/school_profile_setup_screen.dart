import 'package:flutter/material.dart';
import '../../models/school_model.dart';
import '../../models/grade_model.dart';
import '../../services/school_service.dart';
import '../../services/grade_service.dart';

import '../../theme/app_theme.dart';
import 'grade_management_screen.dart';

class SchoolProfileSetupScreen extends StatefulWidget {
  final SchoolModel school;
  
  const SchoolProfileSetupScreen({
    Key? key,
    required this.school,
  }) : super(key: key);

  @override
  State<SchoolProfileSetupScreen> createState() => _SchoolProfileSetupScreenState();
}

class _SchoolProfileSetupScreenState extends State<SchoolProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _websiteController = TextEditingController();
  
  final SchoolService _schoolService = SchoolService();
  final GradeService _gradeService = GradeService();
  
  SchoolType? _selectedSchoolType;
  bool _isLoading = false;
  int _currentStep = 0;
  
  @override
  void initState() {
    super.initState();
    _selectedSchoolType = widget.school.schoolType;
    _descriptionController.text = widget.school.description ?? '';
    _websiteController.text = widget.school.website ?? '';
  }
  
  @override
  void dispose() {
    _descriptionController.dispose();
    _websiteController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('School Profile Setup'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Theme(
              data: Theme.of(context).copyWith(
                colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primaryAccent,
                ),
              ),
              child: Stepper(
                currentStep: _currentStep,
                onStepTapped: (step) {
                  setState(() {
                    _currentStep = step;
                  });
                },
                controlsBuilder: (context, details) {
                  return Row(
                    children: [
                      if (details.stepIndex < 2)
                        ElevatedButton(
                          onPressed: details.onStepContinue,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryAccent,
                          ),
                          child: Text(details.stepIndex == 1 ? 'Complete Setup' : 'Next'),
                        ),
                      const SizedBox(width: 8),
                      if (details.stepIndex > 0)
                        TextButton(
                          onPressed: details.onStepCancel,
                          child: const Text('Back'),
                        ),
                    ],
                  );
                },
                onStepContinue: () {
                  if (_currentStep == 0) {
                    if (_selectedSchoolType != null) {
                      setState(() {
                        _currentStep = 1;
                      });
                    } else {
                      _showSnackBar('Please select a school type');
                    }
                  } else if (_currentStep == 1) {
                    _completeSetup();
                  }
                },
                onStepCancel: () {
                  if (_currentStep > 0) {
                    setState(() {
                      _currentStep--;
                    });
                  }
                },
                steps: [
                  Step(
                    title: const Text('School Type'),
                    content: _buildSchoolTypeStep(),
                    isActive: _currentStep >= 0,
                    state: _currentStep > 0 ? StepState.complete : StepState.indexed,
                  ),
                  Step(
                    title: const Text('Additional Information'),
                    content: _buildAdditionalInfoStep(),
                    isActive: _currentStep >= 1,
                    state: _currentStep > 1 ? StepState.complete : 
                           _currentStep == 1 ? StepState.indexed : StepState.disabled,
                  ),
                  Step(
                    title: const Text('Setup Complete'),
                    content: _buildCompletionStep(),
                    isActive: _currentStep >= 2,
                    state: _currentStep == 2 ? StepState.complete : StepState.disabled,
                  ),
                ],
              ),
            ),
    );
  }
  
  Widget _buildSchoolTypeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select your school type:',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 16),
        ...SchoolType.values.map((type) => RadioListTile<SchoolType>(
          title: Text(_getSchoolTypeDisplayName(type)),
          subtitle: Text(_getSchoolTypeDescription(type)),
          value: type,
          groupValue: _selectedSchoolType,
          onChanged: (value) {
            setState(() {
              _selectedSchoolType = value;
            });
          },
        )),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primaryAccent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.primaryAccent.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.primaryAccent),
                  const SizedBox(width: 8),
                  Text(
                    'What happens next?',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'After selecting your school type, we\'ll automatically create the appropriate grade structure for your school. You can then customize classes for each grade.',
                style: TextStyle(color: Colors.grey[700]),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildAdditionalInfoStep() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Additional School Information (Optional)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'School Description',
              hintText: 'Brief description of your school...',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _websiteController,
            decoration: const InputDecoration(
              labelText: 'School Website',
              hintText: 'https://www.yourschool.com',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value != null && value.isNotEmpty) {
                final uri = Uri.tryParse(value);
                if (uri == null || !uri.hasAbsolutePath) {
                  return 'Please enter a valid URL';
                }
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildCompletionStep() {
    return Column(
      children: [
        const Icon(
          Icons.check_circle,
          color: Colors.green,
          size: 64,
        ),
        const SizedBox(height: 16),
        const Text(
          'Profile Setup Complete!',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Your school profile has been set up successfully. You can now manage grades and classes.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey[600]),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => GradeManagementScreen(
                  school: widget.school.copyWith(
                    schoolType: _selectedSchoolType,
                    isProfileComplete: true,
                    description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
                    website: _websiteController.text.isEmpty ? null : _websiteController.text,
                  ),
                ),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryAccent,
          ),
          child: const Text('Manage Grades & Classes'),
        ),
      ],
    );
  }
  
  String _getSchoolTypeDisplayName(SchoolType type) {
    switch (type) {
      case SchoolType.primary:
        return 'Primary School';
      case SchoolType.secondary:
        return 'Secondary School';
      case SchoolType.combined:
        return 'Combined School';
    }
  }
  
  String _getSchoolTypeDescription(SchoolType type) {
    switch (type) {
      case SchoolType.primary:
        return 'Grades 1-7 (Foundation to Grade 7)';
      case SchoolType.secondary:
        return 'Grades 8-12 (Form 1 to Form 5)';
      case SchoolType.combined:
        return 'Grades 1-12 (Primary and Secondary)';
    }
  }
  
  Future<void> _completeSetup() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      // Update school with profile information
      final updatedSchool = widget.school.copyWith(
        schoolType: _selectedSchoolType,
        isProfileComplete: true,
        description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
        website: _websiteController.text.isEmpty ? null : _websiteController.text,
        updatedAt: DateTime.now(),
      );
      
      await _schoolService.updateSchool(updatedSchool);
      
      // Create predefined grades based on school type
      if (_selectedSchoolType != null) {
        await _gradeService.createPredefinedGrades(widget.school.id, _selectedSchoolType!);
      }
      
      setState(() {
        _currentStep = 2;
        _isLoading = false;
      });
      
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackBar('Failed to complete setup: $e');
    }
  }
  
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}