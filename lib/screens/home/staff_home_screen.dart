import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../theme/app_theme.dart';
import '../../theme/animated_background.dart';
import '../../widgets/kidnekt_logo.dart';
import '../../widgets/enhanced_drawer.dart';
import '../../models/staff_request_model.dart';
import '../../models/school_model.dart';
import '../../services/staff_service.dart';
import '../../services/school_service.dart';
import '../../services/auth_service.dart';

class StaffHomeScreen extends StatefulWidget {
  const StaffHomeScreen({Key? key}) : super(key: key);

  @override
  State<StaffHomeScreen> createState() => _StaffHomeScreenState();
}

class _StaffHomeScreenState extends State<StaffHomeScreen> {
  int _selectedIndex = 0;
  int _xp = 75;
  int _xpMax = 200;
  List<String> _badges = ['New Staff'];
  bool _showConfetti = false;

  void _onNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _logout() {
    Navigator.pushReplacementNamed(context, '/auth', arguments: 'staff');
  }

  void _gainXP() async {
    setState(() {
      _xp += 25;
      if (_xp > _xpMax) {
        _xp = _xp - _xpMax;
        _showConfetti = true;
        _badges.add('Active Staff!');
      }
    });
    if (_showConfetti) {
      await Future.delayed(const Duration(milliseconds: 1200));
      setState(() => _showConfetti = false);
    }
  }

  void _onThemeToggle() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Theme toggle coming soon!')),
    );
  }

  void _onSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings coming soon!')),
    );
  }

  void _onSupport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Support coming soon!')),
    );
  }

  void _onAbout() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('About KidNekt coming soon!')),
    );
  }

  void _onPrivacyPolicy() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Privacy Policy coming soon!')),
    );
  }

  void _onStaffManagement() {
    // Navigate to school joining workflow
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SchoolJoiningScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _StaffDashboard(
        xp: _xp,
        xpMax: _xpMax,
        badges: _badges,
        onGainXP: _gainXP,
      ),
      _StaffRequestsScreen(),
      _StaffNotificationsScreen(),
      _StaffProfileScreen(onLogout: _logout, badges: _badges),
    ];

    return AnimatedBackground(
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: const KidNektLogoSmall(size: 32, color: Colors.white),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications, color: Colors.white),
                  onPressed: () => _onNavTap(2),
                ),
              ],
            ),
            drawer: EnhancedDrawer(
              role: 'staff',
              onLogout: _logout,
              badges: _badges,
              onThemeToggle: _onThemeToggle,
              onGuardianManagement: _onStaffManagement,
              onSettings: _onSettings,
              onSupport: _onSupport,
              onAbout: _onAbout,
              onPrivacyPolicy: _onPrivacyPolicy,
            ),
            body: screens[_selectedIndex],
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: _onNavTap,
              selectedItemColor: AppColors.primaryAccent,
              unselectedItemColor: AppColors.textSecondary,
              backgroundColor: Colors.white.withOpacity(0.95),
              elevation: 12,
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
                BottomNavigationBarItem(icon: Icon(Icons.send), label: 'Requests'),
                BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notifications'),
                BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
              ],
            ),
          ),
          if (_showConfetti)
            Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: Lottie.asset('assets/lottie/confetti.json', repeat: false),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StaffDashboard extends StatelessWidget {
  final int xp;
  final int xpMax;
  final List<String> badges;
  final VoidCallback onGainXP;

  const _StaffDashboard({
    required this.xp,
    required this.xpMax,
    required this.badges,
    required this.onGainXP,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: Column(
            children: [
              const KidNektLogo(size: 80, showSubtitle: false),
              const SizedBox(height: 16),
              Text('Staff Member', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.primaryAccent,
                fontWeight: FontWeight.bold,
              )),
              const SizedBox(height: 8),
              // XP Bar
              Stack(
                children: [
                  Container(
                    height: 18,
                    width: 220,
                    decoration: BoxDecoration(
                      color: AppColors.secondaryAccent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 600),
                    height: 18,
                    width: 220 * (xp / xpMax),
                    decoration: BoxDecoration(
                      color: AppColors.actionButton,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  Positioned.fill(
                    child: Center(
                      child: Text('XP: $xp / $xpMax', style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      )),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Badges
              Wrap(
                alignment: WrapAlignment.center,
                children: badges.map((b) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Chip(
                    label: Text(b, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    backgroundColor: AppColors.highlightInfo,
                    avatar: const Icon(Icons.emoji_events, color: AppColors.primaryAccent, size: 16),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 24),
              // Quick Actions
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.primaryAccent,
                        fontWeight: FontWeight.bold,
                      )),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.actionButton,
                                foregroundColor: AppColors.textPrimary,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              icon: const Icon(Icons.school),
                              label: const Text('Join School'),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const SchoolJoiningScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryAccent,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              icon: const Icon(Icons.update),
                              label: const Text('Update Profile'),
                              onPressed: onGainXP,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StaffRequestsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('My Requests', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primaryAccent,
                  fontWeight: FontWeight.bold,
                )),
                const SizedBox(height: 8),
                Text('Track your school joining requests', style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Placeholder for staff requests
        Center(
          child: Column(
            children: [
              Icon(
                Icons.send_outlined,
                size: 64,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 16),
              Text(
                'No requests yet',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your school joining requests will appear here',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StaffNotificationsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('Notifications', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primaryAccent,
                  fontWeight: FontWeight.bold,
                )),
                const SizedBox(height: 8),
                Text('Stay updated with school activities', style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Column(
            children: [
              Icon(
                Icons.notifications_none,
                size: 64,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 16),
              Text(
                'No notifications',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StaffProfileScreen extends StatelessWidget {
  final VoidCallback onLogout;
  final List<String> badges;

  const _StaffProfileScreen({
    required this.onLogout,
    required this.badges,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.primaryAccent,
                  child: const Icon(Icons.person, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text('Staff Member', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                )),
                const SizedBox(height: 8),
                Text('staff@example.com', style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                )),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: badges.map((b) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Chip(
                      label: Text(b, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      backgroundColor: AppColors.highlightInfo,
                      avatar: const Icon(Icons.emoji_events, color: AppColors.primaryAccent, size: 16),
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  onPressed: onLogout,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// School Joining Screen
class SchoolJoiningScreen extends StatefulWidget {
  const SchoolJoiningScreen({Key? key}) : super(key: key);

  @override
  State<SchoolJoiningScreen> createState() => _SchoolJoiningScreenState();
}

class _SchoolJoiningScreenState extends State<SchoolJoiningScreen> {
  final SchoolService _schoolService = SchoolService();
  final StaffService _staffService = StaffService();
  final AuthService _authService = AuthService();
  
  String? _selectedProvince;
  List<SchoolModel> _schools = [];
  bool _isLoading = false;
  
  final List<String> _provinces = [
    'Alberta', 'British Columbia', 'Manitoba', 'New Brunswick',
    'Newfoundland and Labrador', 'Northwest Territories', 'Nova Scotia',
    'Nunavut', 'Ontario', 'Prince Edward Island', 'Quebec', 'Saskatchewan', 'Yukon'
  ];

  final _qualificationsController = TextEditingController();
  final _experienceController = TextEditingController();
  final _messageController = TextEditingController();
  StaffRole _selectedRole = StaffRole.teacher;

  @override
  void dispose() {
    _qualificationsController.dispose();
    _experienceController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _searchSchools() async {
    if (_selectedProvince == null) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      final schools = await _schoolService.getSchoolsByProvince(_selectedProvince!);
      setState(() {
        _schools = schools;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error searching schools: $e')),
      );
    }
  }

  Future<void> _submitRequest(SchoolModel school) async {
    if (_qualificationsController.text.isEmpty || _experienceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    try {
      final user = _authService.currentUser;
      final userData = await _authService.getCurrentUserData();
      
      if (user != null && userData != null) {
        final request = StaffRequestModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          staffUserId: user.uid,
          schoolId: school.id,
          staffEmail: userData.email,
          staffFirstName: userData.firstName,
          staffLastName: userData.lastName,
          staffRole: _selectedRole,
          qualifications: _qualificationsController.text,
          experience: _experienceController.text,
          message: _messageController.text,
          requestDate: DateTime.now(),
        );

        await _staffService.submitStaffRequest(request);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Request submitted successfully!')),
        );
        
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error submitting request: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join a School'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Province',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedProvince,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Choose a province',
              ),
              items: _provinces.map((province) => DropdownMenuItem(
                value: province,
                child: Text(province),
              )).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedProvince = value;
                  _schools.clear();
                });
                if (value != null) {
                  _searchSchools();
                }
              },
            ),
            const SizedBox(height: 16),
            if (_selectedProvince != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Schools in $_selectedProvince',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_isLoading) const CircularProgressIndicator(),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _schools.isEmpty && !_isLoading
                    ? const Center(child: Text('No schools found'))
                    : ListView.builder(
                        itemCount: _schools.length,
                        itemBuilder: (context, index) {
                          final school = _schools[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(school.name),
                            subtitle: Text('${school.address}, ${school.province}'),
                              trailing: ElevatedButton(
                                onPressed: () => _showRequestDialog(school),
                                child: const Text('Request'),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showRequestDialog(SchoolModel school) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Request to Join ${school.name}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<StaffRole>(
                value: _selectedRole,
                decoration: const InputDecoration(
                  labelText: 'Role',
                  border: OutlineInputBorder(),
                ),
                items: StaffRole.values.map((role) => DropdownMenuItem(
                  value: role,
                  child: Text(role.toString().split('.').last),
                )).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedRole = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _qualificationsController,
                decoration: const InputDecoration(
                  labelText: 'Qualifications *',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _experienceController,
                decoration: const InputDecoration(
                  labelText: 'Experience *',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _messageController,
                decoration: const InputDecoration(
                  labelText: 'Message (Optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _submitRequest(school);
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}