import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../constants/location_constants.dart';
import '../models/join_request_model.dart';
import '../models/school_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/join_request_service.dart';
import '../services/school_service.dart';
import '../theme/animated_background.dart';
import '../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _authService = AuthService();
  final _schoolService = SchoolService();
  final _joinRequestService = JoinRequestService();

  // Controllers
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _schoolNameController = TextEditingController();
  final _schoolEmailController = TextEditingController();
  final _schoolAddressController = TextEditingController();
  final _schoolPhoneController = TextEditingController();
  final _principalNameController = TextEditingController();
  final _schoolSearchController = TextEditingController();

  // State variables
  String _role = 'school';
  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  
  // School-related state
  String? _selectedProvince;
  String? _selectedCity;
  SchoolModel? _selectedSchool;
  List<SchoolModel> _searchResults = [];
  bool _showSearchResults = false;
  bool _isSearching = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _schoolNameController.dispose();
    _schoolEmailController.dispose();
    _schoolAddressController.dispose();
    _schoolPhoneController.dispose();
    _principalNameController.dispose();
    _schoolSearchController.dispose();
    super.dispose();
  }

  Future<void> _searchSchools(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _showSearchResults = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    
    try {
      final results = await _schoolService.searchSchoolsAdvanced(
        searchTerm: query.trim(),
        province: _selectedProvince,
        city: _selectedCity,
      );
      
      setState(() {
        _searchResults = results;
        _showSearchResults = true;
        _isSearching = false;
      });
    } catch (e) {
      setState(() => _isSearching = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error searching schools: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _authenticate() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      if (_isLogin) {
        final userCredential = await _authService.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        if (userCredential != null) {
          // Get user data from Firestore
          final userData = await _authService.getCurrentUserData();
          if (userData != null) {
            _navigateToHome(userData.role);
          }
        }
      } else {
        if (_role == 'school') {
          await _registerSchool();
        } else {
          await _registerUserWithSchoolRequest();
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Authentication failed: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _registerSchool() async {
    // Register user first
    final userCredential = await _authService.registerWithEmailAndPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      role: UserRole.school,
      phoneNumber: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
      schoolId: null,
    );

    if (userCredential != null && userCredential.user != null) {
      // Generate school ID
      final schoolId = DateTime.now().millisecondsSinceEpoch.toString();
      
      // Create school with admin user ID
      final school = SchoolModel(
        id: schoolId,
        name: _schoolNameController.text.trim(),
        contactEmail: _schoolEmailController.text.trim(),
        contactPhone: _schoolPhoneController.text.trim(),
        address: _schoolAddressController.text.trim(),
        principalName: _principalNameController.text.trim(),
        province: _selectedProvince!,
        city: _selectedCity!,
        adminUserId: userCredential.user!.uid,
        staffIds: [],
        isActive: true,
        isVerified: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _schoolService.createSchool(school);

      // Update user with school ID
      await _authService.updateUserSchoolId(userCredential.user!.uid, schoolId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('School registration successful!'),
          backgroundColor: Colors.green,
        ),
      );

      _navigateToHome(UserRole.school);
    }
  }

  Future<void> _registerUserWithSchoolRequest() async {
    // Register user without school ID
    final userCredential = await _authService.registerWithEmailAndPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      role: _getUserRole(),
      phoneNumber: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
      schoolId: null, // Will be set after approval
    );

    if (userCredential != null && userCredential.user != null) {
      // Create join request
      await _joinRequestService.createJoinRequest(
        userId: userCredential.user!.uid,
        schoolId: _selectedSchool!.id,
        requestType: _role == 'staff' ? RequestType.staff : RequestType.parent,
        userFirstName: _firstNameController.text.trim(),
        userLastName: _lastNameController.text.trim(),
        userEmail: _emailController.text.trim(),
        userPhoneNumber: _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : '',
        message: 'Request to join ${_selectedSchool!.name} as ${_role}',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration successful! Your request to join ${_selectedSchool!.name} has been sent.'),
          backgroundColor: Colors.green,
        ),
      );

      _navigateToHome(_getUserRole());
    }
  }

  void _navigateToHome(UserRole userRole) {
    String roleString;
    switch (userRole) {
      case UserRole.school:
        roleString = 'school';
        break;
      case UserRole.staff:
        roleString = 'staff';
        break;
      case UserRole.guardian:
        roleString = 'parent';
        break;
    }
    
    Navigator.pushReplacementNamed(context, '/home', arguments: roleString);
  }

  UserRole _getUserRole() {
    switch (_role) {
      case 'school':
        return UserRole.school;
      case 'staff':
        return UserRole.staff;
      case 'parent':
        return UserRole.guardian;
      default:
        return UserRole.guardian;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                  const SizedBox(height: 40),
                  
                  // Logo and Title
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.primaryAccent.withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primaryAccent,
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryAccent.withOpacity(0.2),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Center(
                            child: ClipOval(
                              child: Image.asset(
                                'assets/lottie/icons/logo1.png',
                                width: 84,
                                height: 84,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'KidNekt',
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            color: AppColors.primaryAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Connecting Schools, Staff & Parents',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Role Selection (only for signup)
                  if (!_isLogin) ...[
                    Text(
                      'I am a:',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildRoleButton('school', 'School Admin'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildRoleButton('staff', 'Staff Member'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildRoleButton('parent', 'Parent'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                  
                  // Form Fields
                  _buildFormFields(),
                  
                  const SizedBox(height: 32),
                  
                  // Submit Button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _authenticate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryAccent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            _isLogin ? 'Sign In' : 'Sign Up',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Toggle Login/Signup
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isLogin = !_isLogin;
                        _clearForm();
                      });
                    },
                    child: Text(
                      _isLogin
                          ? "Don't have an account? Sign Up"
                          : "Already have an account? Sign In",
                      style: TextStyle(
                        color: AppColors.primaryAccent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  }

  Widget _buildRoleButton(String role, String label) {
    final isSelected = _role == role;
    return GestureDetector(
      onTap: () => setState(() => _role = role),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryAccent : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primaryAccent : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textPrimary,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildFormFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Email
        TextFormField(
          controller: _emailController,
          decoration: const InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(Icons.email),
          ),
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        
        // Password
        TextFormField(
          controller: _passwordController,
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                color: AppColors.textSecondary,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
          ),
          obscureText: _obscurePassword,
        ),
        
        // Forgot Password Link (only show during login)
        if (_isLogin) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/forgot-password');
              },
              child: Text(
                'Forgot Password?',
                style: TextStyle(
                  color: AppColors.primaryAccent,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
        
        if (!_isLogin) ...[
          const SizedBox(height: 16),
          
          // First Name
          TextFormField(
            controller: _firstNameController,
            decoration: const InputDecoration(
              labelText: 'First Name',
              prefixIcon: Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 16),
          
          // Last Name
          TextFormField(
            controller: _lastNameController,
            decoration: const InputDecoration(
              labelText: 'Last Name',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 16),
          
          // Phone
          TextFormField(
            controller: _phoneController,
            decoration: const InputDecoration(
              labelText: 'Phone Number (Optional)',
              prefixIcon: Icon(Icons.phone),
            ),
            keyboardType: TextInputType.phone,
          ),
          
          // Role-specific fields
          if (_role == 'school') ..._buildSchoolFields(),
          if (_role == 'staff' || _role == 'parent') ..._buildUserFields(),
        ],
      ],
    );
  }

  List<Widget> _buildSchoolFields() {
    return [
      const SizedBox(height: 16),
      TextFormField(
        controller: _schoolNameController,
        decoration: const InputDecoration(
          labelText: 'School Name',
          prefixIcon: Icon(Icons.school),
        ),
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _schoolEmailController,
        decoration: const InputDecoration(
          labelText: 'School Email',
          prefixIcon: Icon(Icons.email_outlined),
        ),
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _schoolPhoneController,
        decoration: const InputDecoration(
          labelText: 'School Phone',
          prefixIcon: Icon(Icons.phone_outlined),
        ),
        keyboardType: TextInputType.phone,
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _principalNameController,
        decoration: const InputDecoration(
          labelText: 'Principal Name',
          prefixIcon: Icon(Icons.person_outline),
        ),
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _schoolAddressController,
        decoration: const InputDecoration(
          labelText: 'School Address',
          prefixIcon: Icon(Icons.location_on),
        ),
      ),
      const SizedBox(height: 16),
      
      // Province Dropdown
      DropdownButtonFormField<String>(
        value: _selectedProvince,
        decoration: const InputDecoration(
          labelText: 'Province',
          prefixIcon: Icon(Icons.map),
        ),
        items: LocationConstants.provinces.map((province) {
          return DropdownMenuItem(
            value: province,
            child: Text(province),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            _selectedProvince = value;
            _selectedCity = null; // Reset city when province changes
          });
        },
      ),
      const SizedBox(height: 16),
      
      // City Dropdown
      if (_selectedProvince != null)
        DropdownButtonFormField<String>(
          value: _selectedCity,
          decoration: const InputDecoration(
            labelText: 'City',
            prefixIcon: Icon(Icons.location_city),
          ),
          items: LocationConstants.getCitiesForProvince(_selectedProvince!).map((city) {
            return DropdownMenuItem(
              value: city,
              child: Text(city),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedCity = value;
            });
          },
        ),
    ];
  }

  List<Widget> _buildUserFields() {
    return [
      const SizedBox(height: 24),
      Text(
        'School Selection',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 16),
      
      // Province Filter
      DropdownButtonFormField<String>(
        value: _selectedProvince,
        decoration: const InputDecoration(
          labelText: 'Filter by Province',
          prefixIcon: Icon(Icons.map),
        ),
        items: LocationConstants.provinces.map((province) {
          return DropdownMenuItem(
            value: province,
            child: Text(province),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            _selectedProvince = value;
            _selectedCity = null;
            _selectedSchool = null;
            _searchResults = [];
            _showSearchResults = false;
          });
        },
      ),
      const SizedBox(height: 16),
      
      // City Filter
      if (_selectedProvince != null)
        DropdownButtonFormField<String>(
          value: _selectedCity,
          decoration: const InputDecoration(
            labelText: 'Filter by City',
            prefixIcon: Icon(Icons.location_city),
          ),
          items: LocationConstants.getCitiesForProvince(_selectedProvince!).map((city) {
            return DropdownMenuItem(
              value: city,
              child: Text(city),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedCity = value;
              _selectedSchool = null;
              _searchResults = [];
              _showSearchResults = false;
            });
          },
        ),
      const SizedBox(height: 16),
      
      // School Search
      TextFormField(
        controller: _schoolSearchController,
        decoration: InputDecoration(
          labelText: 'Search Schools',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _isSearching ? const CircularProgressIndicator() : null,
        ),
        onChanged: _searchSchools,
      ),
      
      // Search Results
      if (_showSearchResults) ...[
        const SizedBox(height: 16),
        Container(
          constraints: const BoxConstraints(maxHeight: 200),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _searchResults.length,
            itemBuilder: (context, index) {
              final school = _searchResults[index];
              return ListTile(
                leading: const Icon(Icons.school, color: AppColors.primaryAccent),
                title: Text(
                  school.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(school.contactEmail),
                    Text('${school.city}, ${school.province}'),
                  ],
                ),
                onTap: () {
                  setState(() {
                    _selectedSchool = school;
                    _schoolSearchController.text = school.name;
                    _showSearchResults = false;
                  });
                },
              );
            },
          ),
        ),
      ],
      
      // Selected School Display
      if (_selectedSchool != null) ...[
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primaryAccent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.primaryAccent.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.school, color: AppColors.primaryAccent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedSchool!.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(_selectedSchool!.contactEmail),
                    Text('${_selectedSchool!.city}, ${_selectedSchool!.province}'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ];
  }

  void _clearForm() {
    _emailController.clear();
    _passwordController.clear();
    _firstNameController.clear();
    _lastNameController.clear();
    _phoneController.clear();
    _schoolNameController.clear();
    _schoolEmailController.clear();
    _schoolAddressController.clear();
    _schoolSearchController.clear();
    
    setState(() {
      _selectedProvince = null;
      _selectedCity = null;
      _selectedSchool = null;
      _searchResults = [];
      _showSearchResults = false;
    });
  }
}