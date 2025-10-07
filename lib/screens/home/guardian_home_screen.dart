import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../theme/app_theme.dart';
import '../../theme/animated_background.dart';
import '../../widgets/kidnekt_logo.dart';
import '../../widgets/enhanced_drawer.dart';
import '../guardian/guardian_management_screen.dart';
import '../guardian/child_management_screen.dart';
import '../../services/auth_service.dart';
import '../../services/child_service.dart';
import '../../services/event_service.dart';
import '../../services/notification_service.dart';
import '../../models/user_model.dart';
import '../../models/child_model.dart';
import '../../models/event_model.dart';
import '../../models/notification_model.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_handler_widget.dart';
import '../../widgets/loading_state_widget.dart';
import '../../widgets/modern_button.dart';
import '../../widgets/modern_card.dart';
import '../../widgets/responsive_layout.dart';

class GuardianHomeScreen extends StatefulWidget {
  const GuardianHomeScreen({Key? key}) : super(key: key);

  @override
  State<GuardianHomeScreen> createState() => _GuardianHomeScreenState();
}

class _GuardianHomeScreenState extends State<GuardianHomeScreen> {
  int _selectedIndex = 0;
  bool _showConfetti = false;
  
  final AuthService _authService = AuthService();
  final ChildService _childService = ChildService();
  final EventService _eventService = EventService();
  final NotificationService _notificationService = NotificationService();
  
  UserModel? _currentUser;
  List<ChildModel> _children = [];
  List<EventModel> _events = [];
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;
  bool _isLoadingChildren = false;
  bool _isLoadingEvents = false;
  bool _isLoadingNotifications = false;
  
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _refreshData() async {
    await _loadUserData();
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
        
        // Load children, events, and notifications
        await Future.wait([
          _loadChildren(),
          _loadEvents(),
          _loadNotifications(),
        ]);
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Failed to load user data';
      });
      print('Error loading user data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  Future<void> _loadChildren() async {
    try {
      setState(() {
        _isLoadingChildren = true;
      });
      
      if (_currentUser != null) {
        final children = await _childService.getChildrenByParent(_currentUser!.id);
        setState(() {
          _children = children;
        });
      }
    } catch (e) {
      print('Error loading children: $e');
      // Handle children loading error gracefully
      setState(() {
        _children = [];
      });
    } finally {
      setState(() {
        _isLoadingChildren = false;
      });
    }
  }
  
  Future<void> _loadEvents() async {
    try {
      setState(() {
        _isLoadingEvents = true;
      });
      
      if (_currentUser?.schoolId != null) {
        final events = await _eventService.getSchoolEvents(
          schoolId: _currentUser!.schoolId!,
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 30)),
        );
        setState(() {
          _events = events.take(5).toList(); // Show only next 5 events
        });
      }
    } catch (e) {
      print('Error loading events: $e');
      // Handle events loading error gracefully
      setState(() {
        _events = [];
      });
    } finally {
      setState(() {
        _isLoadingEvents = false;
      });
    }
  }
  
  Future<void> _loadNotifications() async {
    try {
      setState(() {
        _isLoadingNotifications = true;
      });
      
      if (_currentUser != null) {
        final notifications = await _notificationService.getUserNotifications(_currentUser!.id, userId: _currentUser!.id);
        setState(() {
          _notifications = notifications.take(5).toList(); // Show only latest 5 notifications
        });
      }
    } catch (e) {
      print('Error loading notifications: $e');
      // Handle notifications loading error gracefully
      setState(() {
        _notifications = [];
      });
    } finally {
      setState(() {
        _isLoadingNotifications = false;
      });
    }
  }

  void _onNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _logout() {
    Navigator.pushReplacementNamed(context, '/auth', arguments: 'parent');
  }



  void _onGuardianManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const GuardianManagementScreen(),
      ),
    );
  }

  void _onChildManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ChildManagementScreen(),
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
    // TODO: Navigate to settings screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings coming soon!')),
    );
  }

  void _onSupport() {
    // TODO: Navigate to support screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Support coming soon!')),
    );
  }

  void _onAbout() {
    // TODO: Navigate to about screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('About KidNekt coming soon!')),
    );
  }

  void _onPrivacyPolicy() {
    // TODO: Navigate to privacy policy screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Privacy Policy coming soon!')),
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
              message: 'Loading your dashboard...',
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
      _GuardianDashboard(
        onChildManagement: _onChildManagement,
        currentUser: _currentUser,
        children: _children,
        isLoadingChildren: _isLoadingChildren,
        onRefresh: _refreshData,
      ),
      _GuardianEventsScreen(
        events: _events,
        isLoadingEvents: _isLoadingEvents,
        onRefresh: _refreshData,
      ),
      _GuardianNotificationsScreen(
        notifications: _notifications,
        isLoadingNotifications: _isLoadingNotifications,
        onRefresh: _refreshData,
      ),
      _GuardianProfileScreen(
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
              role: 'parent',
              onLogout: _logout,
              badges: [],
              onThemeToggle: _onThemeToggle,
              onGuardianManagement: _onGuardianManagement,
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
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
                BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Events'),
                BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Updates'),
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

class _GuardianDashboard extends StatelessWidget {
  final VoidCallback onChildManagement;
  final UserModel? currentUser;
  final List<ChildModel> children;
  final bool isLoadingChildren;
  final VoidCallback onRefresh;

  const _GuardianDashboard({
    required this.onChildManagement,
    required this.currentUser,
    required this.children,
    required this.isLoadingChildren,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
        Center(
          child: Column(
            children: [
              const KidNektLogo(size: 80, showSubtitle: false),
              const SizedBox(height: 16),
              Text(
                currentUser != null ? 'Welcome, ${currentUser!.firstName}!' : 'Welcome, Guardian!',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primaryAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your Dashboard',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              
              // Upcoming Events Card
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.event, color: AppColors.primaryAccent, size: 24),
                          const SizedBox(width: 8),
                          Text('Upcoming Events', style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
                                'This is where all upcoming school events will appear. Stay tuned for exciting activities!',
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
              
              // Attendance Overview Card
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
                          Text('Attendance Overview', style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.primaryAccent,
                            fontWeight: FontWeight.bold,
                          )),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (children.isEmpty)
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
                                  'Add your children to view their attendance records and track their school progress.',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...children.map((child) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: AppColors.primaryAccent,
                                radius: 16,
                                child: Text(
                                  child.firstName[0].toUpperCase(),
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${child.firstName} ${child.lastName}',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Present',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )).toList(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Announcements Card
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.campaign, color: AppColors.primaryAccent, size: 24),
                          const SizedBox(width: 8),
                          Text('School Announcements', style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
                                'Important school announcements and updates will be displayed here to keep you informed.',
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
                              icon: const Icon(Icons.info_outline),
                              label: const Text('Report Absence'),
                              onPressed: () {
                                // TODO: Show absence dialog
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
                              icon: const Icon(Icons.check_circle),
                              label: const Text('Mark Read'),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Mark as read coming soon!')),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.highlightInfo,
                            foregroundColor: AppColors.textPrimary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          icon: isLoadingChildren 
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.child_care),
                          label: Text(isLoadingChildren ? 'Loading...' : 'Manage Children'),
                          onPressed: isLoadingChildren ? null : onChildManagement,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ));
  }
}

class _GuardianEventsScreen extends StatelessWidget {
  final List<EventModel> events;
  final bool isLoadingEvents;
  final VoidCallback onRefresh;
  
  const _GuardianEventsScreen({
    required this.events,
    required this.isLoadingEvents,
    required this.onRefresh,
  });
  
  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('Upcoming Events', style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
        if (isLoadingEvents)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          )
        else if (events.isEmpty)
          EmptyStateWidget(
            icon: Icons.event_busy,
            title: 'No Events',
            subtitle: 'No upcoming events at this time.',
            actionText: 'Refresh',
            onAction: onRefresh,
          )
        else
          ...events.map((event) => AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.only(bottom: 16),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 6,
              child: ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.event,
                    color: AppColors.primaryAccent,
                  ),
                ),
                title: Text(
                  event.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
                subtitle: Text(
                  event.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                trailing: Text(
                  '${event.startDate.day}/${event.startDate.month}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          )),
        ],
      ),
    );
  }
}

class _GuardianNotificationsScreen extends StatelessWidget {
  final List<NotificationModel> notifications;
  final bool isLoadingNotifications;
  final VoidCallback onRefresh;
  
  const _GuardianNotificationsScreen({
    required this.notifications,
    required this.isLoadingNotifications,
    required this.onRefresh,
  });
  
  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('School Updates', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primaryAccent,
                  fontWeight: FontWeight.bold,
                )),
                const SizedBox(height: 8),
                Text('Important notifications from school', style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (isLoadingNotifications)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          )
        else if (notifications.isEmpty)
          EmptyStateWidget(
            icon: Icons.notifications_off,
            title: 'No Notifications',
            subtitle: 'No notifications at this time.',
            actionText: 'Refresh',
            onAction: onRefresh,
          )
        else
          ...notifications.map((notification) => AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.only(bottom: 16),
            child: Card(
              color: notification.type == 'alert' ? Colors.red.withOpacity(0.1) : AppColors.highlightInfo,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 4,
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
                title: Text(
                  notification.message,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                trailing: Text(
                  '${notification.createdAt.day}/${notification.createdAt.month}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          )).toList(),
        ],
      ),
    );
  }
}

class _GuardianProfileScreen extends StatelessWidget {
  final VoidCallback onLogout;
  final UserModel? currentUser;

  const _GuardianProfileScreen({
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
            currentUser != null ? '${currentUser!.firstName} ${currentUser!.lastName}' : 'Guardian Profile',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.primaryAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (currentUser != null) ...[
            const SizedBox(height: 8),
            Text(
              currentUser!.email,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 12),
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