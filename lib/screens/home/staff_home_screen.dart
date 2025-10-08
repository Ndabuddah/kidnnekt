import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../theme/app_theme.dart';
import '../../theme/animated_background.dart';
import '../../widgets/kidnekt_logo.dart';
import '../../widgets/enhanced_drawer.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_handler_widget.dart';
import '../../widgets/loading_state_widget.dart';
import '../../widgets/modern_button.dart';
import '../../widgets/modern_card.dart';
import '../../widgets/responsive_layout.dart';
import '../../models/staff_request_model.dart';
import '../../models/school_model.dart';
import '../../models/user_model.dart';
import '../../models/notification_model.dart';
import '../../services/staff_service.dart';
import '../../services/school_service.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../event_management_screen.dart';
import '../settings_screen.dart';
import '../support_screen.dart';
import '../about_screen.dart';

class StaffHomeScreen extends StatefulWidget {
  const StaffHomeScreen({Key? key}) : super(key: key);

  @override
  State<StaffHomeScreen> createState() => _StaffHomeScreenState();
}

class _StaffHomeScreenState extends State<StaffHomeScreen> {
  int _selectedIndex = 0;
  bool _showConfetti = false;
  
  // Services
  final AuthService _authService = AuthService();
  final NotificationService _notificationService = NotificationService();
  final StaffService _staffService = StaffService();
  
  // State variables for real data
  UserModel? _currentUser;
  List<NotificationModel> _notifications = [];
  List<StaffRequestModel> _staffRequests = [];
  bool _isLoading = true;
  
  // Error handling and loading states
  bool _hasError = false;
  String _errorMessage = '';
  bool _isLoadingNotifications = false;
  bool _isLoadingStaffRequests = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _refreshData() async {
    setState(() {
      _hasError = false;
      _errorMessage = '';
    });
    await _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = '';
    });
    
    try {
      final user = await _authService.getCurrentUserData();
      if (user != null) {
        setState(() {
          _currentUser = user;
        });
        await Future.wait([
          _loadNotifications(),
          _loadStaffRequests(),
        ]);
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Failed to load user data: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoadingNotifications = true;
    });
    
    try {
      if (_currentUser?.schoolId != null) {
        final notifications = await _notificationService.getUserNotifications(_currentUser!.id, userId: _currentUser!.id);
        setState(() {
          _notifications = notifications;
        });
      }
    } catch (e) {
      setState(() {
        _notifications = [];
      });
    } finally {
      setState(() {
        _isLoadingNotifications = false;
      });
    }
  }

  Future<void> _loadStaffRequests() async {
    setState(() {
      _isLoadingStaffRequests = true;
    });
    
    try {
      final requests = await _staffService.getStaffRequestsByUserId(_currentUser!.id);
      setState(() {
        _staffRequests = requests;
      });
    } catch (e) {
      setState(() {
        _staffRequests = [];
      });
    } finally {
      setState(() {
        _isLoadingStaffRequests = false;
      });
    }
  }

  void _onNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _logout() {
    Navigator.pushReplacementNamed(context, '/auth', arguments: 'staff');
  }



  void _onThemeToggle() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Theme toggle coming soon!')),
    );
  }

  void _onSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    );
  }

  void _onSupport() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SupportScreen(),
      ),
    );
  }

  void _onAbout() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AboutScreen(),
      ),
    );
  }

  void _onPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'This is where the Privacy Policy content would be displayed. '
            'It would include information about how we collect, use, and protect user data, '
            'compliance with privacy regulations, and user rights regarding their personal information.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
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
    if (_isLoading) {
      return const LoadingStateWidget(
        type: LoadingType.circular,
        message: 'Loading staff dashboard...',
      );
    }

    if (_hasError) {
      return ErrorHandlerWidget(
        errorType: _errorMessage.contains('auth') ? ErrorType.permission : ErrorType.general,
        title: 'Unable to Load Dashboard',
        message: _errorMessage,
        onRetry: _refreshData,
      );
    }

    return ErrorBoundary(
      child: Builder(
        builder: (context) {
          final screens = [
            _StaffDashboard(
              currentUser: _currentUser,
              onRefresh: _refreshData,
            ),
            _currentUser?.schoolId != null 
              ? EventManagementScreen(
                  schoolId: _currentUser!.schoolId!,
                  userId: _currentUser!.id,
                )
              : const _NoSchoolEventsScreen(),
            _StaffRequestsScreen(
              staffRequests: _staffRequests,
              isLoadingStaffRequests: _isLoadingStaffRequests,
              onRefresh: _refreshData,
            ),
            _StaffNotificationsScreen(
              notifications: _notifications,
              isLoadingNotifications: _isLoadingNotifications,
              onRefresh: _refreshData,
            ),
            _StaffProfileScreen(
              onLogout: _logout,
              currentUser: _currentUser,
            ),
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
                    badges: [],
                    onThemeToggle: _onThemeToggle,
                    onGuardianManagement: _onStaffManagement,
                    onSettings: _onSettings,
                    onSupport: _onSupport,
                    onAbout: _onAbout,
                    onPrivacyPolicy: _onPrivacyPolicy,
                  ),
                  body: screens[_selectedIndex],
                  bottomNavigationBar: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 12,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: BottomNavigationBar(
                      currentIndex: _selectedIndex,
                      onTap: _onNavTap,
                      selectedItemColor: AppColors.primaryAccent,
                      unselectedItemColor: AppColors.textSecondary,
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      type: BottomNavigationBarType.fixed,
                      items: const [
                        BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
                        BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Events'),
                        BottomNavigationBarItem(icon: Icon(Icons.send), label: 'Requests'),
                        BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notifications'),
                        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
                      ],
                    ),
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
        },
      ),
    );
  }
}

class _NoSchoolEventsScreen extends StatelessWidget {
  const _NoSchoolEventsScreen();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.school_outlined,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 24),
          Text(
            'Join a School First',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'You need to join a school to manage events',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SchoolJoiningScreen(),
                ),
              );
            },
            icon: const Icon(Icons.school),
            label: const Text('Join School'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StaffDashboard extends StatelessWidget {
  final UserModel? currentUser;
  final VoidCallback onRefresh;

  const _StaffDashboard({
    required this.currentUser,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ResponsiveContainer(
        child: SafeScrollView(
          padding: ResponsiveSpacing.getPadding(context),
          children: [
        Center(
          child: Column(
            children: [
              const KidNektLogo(size: 80, showSubtitle: false),
              const SizedBox(height: 16),
              Text(
                currentUser != null ? 'Welcome, ${currentUser!.firstName}!' : 'Welcome, Staff Member!',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primaryAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Staff Dashboard',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              
              // School Status Card
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.school, color: AppColors.primaryAccent, size: 24),
                          const SizedBox(width: 8),
                          Text('School Status', style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.primaryAccent,
                            fontWeight: FontWeight.bold,
                          )),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (currentUser?.schoolId == null)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.highlightInfo.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.highlightInfo.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline, color: AppColors.highlightInfo, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'You are not currently associated with a school. Submit a staff request to join a school.',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Row(
                          children: [
                            Icon(Icons.check_circle, color: AppColors.actionButton, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Connected to school',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.actionButton,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Today's Events Card
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.event_available, color: AppColors.primaryAccent, size: 24),
                          const SizedBox(width: 8),
                          Text('Today\'s Events', style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.primaryAccent,
                            fontWeight: FontWeight.bold,
                          )),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.highlightInfo.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.highlightInfo.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: AppColors.highlightInfo, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Today\'s scheduled events will appear here. Create events to get started!',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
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
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Profile update coming soon!')),
                                );
                              },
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
        ),
      ),
    );
  }
}

class _StaffRequestsScreen extends StatelessWidget {
  final List<StaffRequestModel> staffRequests;
  final bool isLoadingStaffRequests;
  final VoidCallback onRefresh;
  
  const _StaffRequestsScreen({
    required this.staffRequests,
    required this.isLoadingStaffRequests,
    required this.onRefresh,
  });
  
  @override
  Widget build(BuildContext context) {
    if (isLoadingStaffRequests) {
      return const LoadingStateWidget(
        type: LoadingType.circular,
        message: 'Loading requests...',
      );
    }

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ResponsiveContainer(
        child: SafeScrollView(
          padding: ResponsiveSpacing.getPadding(context),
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
        if (staffRequests.isEmpty)
          EmptyStateWidget(
            icon: Icons.send_outlined,
            title: 'No requests yet',
            subtitle: 'Your school joining requests will appear here',
          )
        else
          ...staffRequests.map((request) => ModernCard(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 16),
            child: ListTile(
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _getStatusColor(request.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getStatusIcon(request.status),
                  color: _getStatusColor(request.status),
                ),
              ),
              title: FlexibleText(
                'Request to School',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: FlexibleText(
                'Role: ${request.staffRole.toString().split('.').last}\nStatus: ${request.status.toString().split('.').last}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              trailing: OverflowSafeRow(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FlexibleText(
                    '${request.requestDate.day}/${request.requestDate.month}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          )),
          ],
        ),
      ),
    );
  }
  
  Color _getStatusColor(StaffRequestStatus status) {
    switch (status) {
      case StaffRequestStatus.pending:
        return Colors.orange;
      case StaffRequestStatus.approved:
        return Colors.green;
      case StaffRequestStatus.rejected:
        return Colors.red;
    }
  }
  
  IconData _getStatusIcon(StaffRequestStatus status) {
    switch (status) {
      case StaffRequestStatus.pending:
        return Icons.hourglass_empty;
      case StaffRequestStatus.approved:
        return Icons.check_circle;
      case StaffRequestStatus.rejected:
        return Icons.cancel;
    }
  }
}

class _StaffNotificationsScreen extends StatelessWidget {
  final List<NotificationModel> notifications;
  final bool isLoadingNotifications;
  final VoidCallback onRefresh;
  
  const _StaffNotificationsScreen({
    required this.notifications,
    required this.isLoadingNotifications,
    required this.onRefresh,
  });
  
  @override
  Widget build(BuildContext context) {
    if (isLoadingNotifications) {
      return const LoadingStateWidget(
        type: LoadingType.circular,
        message: 'Loading notifications...',
      );
    }

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ResponsiveContainer(
        child: SafeScrollView(
          padding: ResponsiveSpacing.getPadding(context),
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
        if (notifications.isEmpty)
          EmptyStateWidget(
            icon: Icons.notifications_none,
            title: 'No notifications',
            subtitle: 'Stay updated with school activities',
          )
        else
          ...notifications.map((notification) => ModernCard(
            margin: const EdgeInsets.only(bottom: 16),
            color: notification.type == 'alert' ? Colors.red.withOpacity(0.1) : AppColors.highlightInfo,
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: notification.type == 'alert' ? Colors.red.withOpacity(0.2) : AppColors.primaryAccent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  notification.type == 'alert' ? Icons.warning : Icons.info,
                  color: notification.type == 'alert' ? Colors.red : AppColors.primaryAccent,
                ),
              ),
              title: FlexibleText(
                notification.message,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              trailing: OverflowSafeRow(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FlexibleText(
                    '${notification.createdAt.day}/${notification.createdAt.month}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          )),
          ],
        ),
      ),
    );
  }
}

class _StaffProfileScreen extends StatelessWidget {
  final VoidCallback onLogout;
  final UserModel? currentUser;

  const _StaffProfileScreen({
    required this.onLogout,
    required this.currentUser,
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
                Text(
                  currentUser != null ? '${currentUser!.firstName} ${currentUser!.lastName}' : 'Staff Member',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  currentUser?.email ?? 'No email',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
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