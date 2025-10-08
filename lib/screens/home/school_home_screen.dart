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
import '../event/event_creation_screen.dart';
import '../staff_requests_screen.dart';
import '../settings_screen.dart';
import '../support_screen.dart';
import '../about_screen.dart';
import '../../services/auth_service.dart';
import '../../services/event_service.dart';
import '../../services/notification_service.dart';
import '../../services/school_service.dart';
import '../../services/join_request_service.dart';
import '../../models/user_model.dart';
import '../../models/event_model.dart';
import '../../models/notification_model.dart';
import '../../models/staff_request_model.dart';
import '../../models/join_request_model.dart';

class SchoolHomeScreen extends StatefulWidget {
  const SchoolHomeScreen({Key? key}) : super(key: key);

  @override
  State<SchoolHomeScreen> createState() => _SchoolHomeScreenState();
}

class _SchoolHomeScreenState extends State<SchoolHomeScreen> {
  int _selectedIndex = 0;
  bool _showConfetti = false;
  
  // Services
  final AuthService _authService = AuthService();
  final EventService _eventService = EventService();
  final NotificationService _notificationService = NotificationService();
  final SchoolService _schoolService = SchoolService();
  final JoinRequestService _joinRequestService = JoinRequestService();
  
  // State variables for real data
  UserModel? _currentUser;
  List<EventModel> _events = [];
  List<NotificationModel> _notifications = [];
  List<StaffRequestModel> _staffRequests = [];
  List<JoinRequestModel> _joinRequests = [];
  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;
  bool _isLoadingEvents = false;
  bool _isLoadingNotifications = false;
  bool _isLoadingStaffRequests = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      setState(() {
        _isLoading = true;
        _hasError = false;
        _errorMessage = null;
      });
      
      final user = await _authService.getCurrentUserData();
      if (user != null) {
        setState(() {
          _currentUser = user;
        });
        await Future.wait([
          _loadEvents(),
          _loadNotifications(),
          _loadStaffRequests(),
        ]);
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = ErrorHandler.getUserFriendlyMessage(e);
      });
      print('Error loading user data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshData() async {
    await _loadUserData();
  }

  Future<void> _loadEvents() async {
    if (_currentUser?.schoolId != null) {
      try {
        setState(() {
          _isLoadingEvents = true;
        });
        
        final events = await _eventService.getSchoolEvents(
          schoolId: _currentUser!.schoolId!,
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        );
        setState(() {
          _events = events.take(5).toList();
        });
      } catch (e) {
        print('Error loading events: $e');
        setState(() {
          _events = [];
        });
      } finally {
        setState(() {
          _isLoadingEvents = false;
        });
      }
    }
  }

  Future<void> _loadNotifications() async {
    if (_currentUser?.schoolId != null) {
      try {
        setState(() {
          _isLoadingNotifications = true;
        });
        
        final notifications = await _notificationService.getUserNotifications(_currentUser!.id, userId: _currentUser!.id);
        setState(() {
          _notifications = notifications;
        });
      } catch (e) {
        print('Error loading notifications: $e');
        setState(() {
          _notifications = [];
        });
      } finally {
        setState(() {
          _isLoadingNotifications = false;
        });
      }
    }
  }

  Future<void> _loadStaffRequests() async {
    if (_currentUser != null) {
      try {
        setState(() {
          _isLoadingStaffRequests = true;
        });
        
        // Validate that the user is actually the admin of a school
        final school = await _schoolService.getSchoolByAdminId(_currentUser!.id);
        if (school != null) {
          // Load both staff_requests and join_requests for staff members
          final staffRequests = await _schoolService.getStaffRequestsForSchool(school.id);
          final joinRequests = await _joinRequestService.getPendingRequestsForSchool(school.id);
          
          // Filter join requests to only include staff requests
          final staffJoinRequests = joinRequests.where((request) => request.requestType == RequestType.staff).toList();
          
          setState(() {
            _staffRequests = staffRequests;
            _joinRequests = staffJoinRequests;
          });
        } else {
          setState(() {
            _staffRequests = [];
            _joinRequests = [];
          });
        }
      } catch (e) {
        print('Error loading staff requests: $e');
        setState(() {
          _staffRequests = [];
          _joinRequests = [];
        });
      } finally {
        setState(() {
          _isLoadingStaffRequests = false;
        });
      }
    }
  }

  void _onNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _logout() {
    Navigator.pushReplacementNamed(context, '/auth', arguments: 'school');
  }



  void _onEventCreation() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const EventCreationScreen(),
      ),
    );
  }

  void _onThemeToggle() {
    // TODO: Implement theme toggle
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




  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return AnimatedBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: LoadingStateWidget(
              message: 'Loading school dashboard...',
            ),
          ),
        ),
      );
    }

    if (_hasError) {
      return AnimatedBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: ErrorHandlerWidget(
            title: 'Unable to Load Dashboard',
            message: _errorMessage ?? 'Something went wrong while loading your data.',
            onRetry: _refreshData,
            errorType: ErrorType.general,
          ),
        ),
      );
    }

    if (_currentUser == null) {
      return AnimatedBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: ErrorHandlerWidget(
            title: 'Authentication Required',
            message: 'Please log in to access your dashboard.',
            onRetry: _refreshData,
            errorType: ErrorType.permission,
          ),
        ),
      );
    }

    final screens = [
      _SchoolDashboard(
        currentUser: _currentUser,
        onRefresh: _refreshData,
      ),
      _SchoolEventsScreen(
        events: _events,
        isLoadingEvents: _isLoadingEvents,
        onRefresh: _refreshData,
      ),
      _SchoolNotificationsScreen(
        notifications: _notifications,
        isLoadingNotifications: _isLoadingNotifications,
        onRefresh: _refreshData,
      ),
      _SchoolProfileScreen(
        onLogout: _logout,
        currentUser: _currentUser,
      ),
    ];

    // Staff requests screen is handled separately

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
              role: 'school',
              onLogout: _logout,
              badges: [],
              onThemeToggle: _onThemeToggle,
              onGuardianManagement: _onEventCreation, // For school, this will be event creation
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
  }
}

class _SchoolDashboard extends StatelessWidget {
  final UserModel? currentUser;
  final VoidCallback onRefresh;

  const _SchoolDashboard({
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
                currentUser != null 
                  ? 'Welcome, ${currentUser!.firstName}!' 
                  : 'Welcome, Administrator!',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primaryAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'School Administration Dashboard',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              
              // School Overview Card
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
                          const SizedBox(width: 12),
                          Text('School Overview', style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.primaryAccent,
                            fontWeight: FontWeight.bold,
                          )),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Active Staff', style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                )),
                                Text('12', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: AppColors.primaryAccent,
                                  fontWeight: FontWeight.bold,
                                )),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Total Students', style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                )),
                                Text('245', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: AppColors.primaryAccent,
                                  fontWeight: FontWeight.bold,
                                )),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Recent Activity Card
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.timeline, color: AppColors.primaryAccent, size: 24),
                          const SizedBox(width: 12),
                          Text('Recent Activity', style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.primaryAccent,
                            fontWeight: FontWeight.bold,
                          )),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text('• 3 new staff requests pending approval', style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      Text('• 2 events scheduled for this week', style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      Text('• 15 new student registrations', style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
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
                              icon: const Icon(Icons.add),
                              label: const Text('Create Event'),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const EventCreationScreen(),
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
                              icon: const Icon(Icons.people),
                              label: const Text('Staff Requests'),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const StaffRequestsScreen(),
                                  ),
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
    )));
  }
}

class _SchoolEventsScreen extends StatelessWidget {
  final List<EventModel> events;
  final bool isLoadingEvents;
  final VoidCallback onRefresh;

  const _SchoolEventsScreen({
    required this.events,
    required this.isLoadingEvents,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoadingEvents) {
      return const LoadingStateWidget(
        type: LoadingType.circular,
        message: 'Loading events...',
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
                Text('Event Management', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primaryAccent,
                  fontWeight: FontWeight.bold,
                )),
                const SizedBox(height: 8),
                Text('Create and manage school events', style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (events.isEmpty)
          EmptyStateWidget(
            icon: Icons.event_busy,
            title: 'No Events Scheduled',
            subtitle: 'Create your first school event to get started',
            actionText: 'Create Event',
            onAction: () {
              // Navigate to create event screen
            },
          )
        else
          ...events.map((event) => AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.only(bottom: 16),
            child: ModernCard(
              color: Colors.white,
              child: ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.actionButton.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.event,
                    color: AppColors.actionButton,
                  ),
                ),
                title: FlexibleText(
                  event.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
                subtitle: FlexibleText(
                  event.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                  maxLines: 2,
                ),
                trailing: OverflowSafeRow(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${event.startDate.day}/${event.startDate.month}/${event.startDate.year}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${event.startDate.hour}:${event.startDate.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          )),
          ],
        ),
      ),
    );
  }
}

class _SchoolNotificationsScreen extends StatelessWidget {
  final List<NotificationModel> notifications;
  final bool isLoadingNotifications;
  final VoidCallback onRefresh;

  const _SchoolNotificationsScreen({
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
                Text('Notification Center', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primaryAccent,
                  fontWeight: FontWeight.bold,
                )),
                const SizedBox(height: 8),
                Text('Track your communication with parents', style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (notifications.isEmpty)
          EmptyStateWidget(
            icon: Icons.notifications_off,
            title: 'No Notifications',
            subtitle: 'All caught up! New notifications will appear here',
          )
        else
          ...notifications.map((notification) => AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.only(bottom: 16),
            child: ModernCard(
              color: notification.type == NotificationType.alert 
                ? AppColors.actionButton.withOpacity(0.1) 
                : AppColors.highlightInfo,
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: notification.type == NotificationType.alert 
                      ? AppColors.actionButton.withOpacity(0.2) 
                      : AppColors.primaryAccent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    notification.type == NotificationType.alert ? Icons.warning : Icons.info,
                    color: notification.type == NotificationType.alert 
                      ? AppColors.actionButton 
                      : AppColors.primaryAccent,
                  ),
                ),
                title: FlexibleText(
                  notification.message,
                  style: Theme.of(context).textTheme.bodyLarge,
                  maxLines: 3,
                ),
                trailing: OverflowSafeRow(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${notification.createdAt.day}/${notification.createdAt.month}/${notification.createdAt.year}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          )).toList(),
          ],
        ),
      ),
    );
  }
}

class _SchoolProfileScreen extends StatelessWidget {
  final VoidCallback onLogout;
  final UserModel? currentUser;

  const _SchoolProfileScreen({
    required this.onLogout,
    required this.currentUser,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const KidNektLogo(size: 100, showSubtitle: false),
          const SizedBox(height: 24),
          Text(
            currentUser != null 
              ? '${currentUser!.firstName} ${currentUser!.lastName}'
              : 'School Administrator',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.primaryAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (currentUser?.email != null)
            Text(
              currentUser!.email,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.actionButton,
              foregroundColor: AppColors.textPrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: onLogout,
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}