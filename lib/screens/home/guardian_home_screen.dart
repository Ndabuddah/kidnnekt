import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../theme/app_theme.dart';
import '../../theme/animated_background.dart';
import '../../widgets/kidnekt_logo.dart';
import '../../widgets/enhanced_drawer.dart';
import '../guardian/guardian_management_screen.dart';
import '../guardian/child_management_screen.dart';
import '../guardian/absence_report_screen.dart';
import '../settings_screen.dart';
import '../support_screen.dart';
import '../about_screen.dart';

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

class DashboardCardData {
  final String title;
  final String subtitle;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  DashboardCardData({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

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

  void _onAddChild() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ChildManagementScreen(),
      ),
    ).then((_) {
      _loadChildren(); // Refresh the children list when returning
    });
  }

  void _onReportAbsence() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AbsenceReportScreen(
          children: _children,
        ),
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
        onAddChild: _onAddChild,
        onReportAbsence: _onReportAbsence,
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
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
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
                selectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 11,
                ),
                items: [
                  BottomNavigationBarItem(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _selectedIndex == 0 ? AppColors.primaryAccent.withOpacity(0.1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: FaIcon(
                        FontAwesomeIcons.house,
                        size: _selectedIndex == 0 ? 22 : 20,
                      ),
                    ),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _selectedIndex == 1 ? AppColors.primaryAccent.withOpacity(0.1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: FaIcon(
                        FontAwesomeIcons.calendar,
                        size: _selectedIndex == 1 ? 22 : 20,
                      ),
                    ),
                    label: 'Events',
                  ),
                  BottomNavigationBarItem(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _selectedIndex == 2 ? AppColors.primaryAccent.withOpacity(0.1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: FaIcon(
                        FontAwesomeIcons.bell,
                        size: _selectedIndex == 2 ? 22 : 20,
                      ),
                    ),
                    label: 'Updates',
                  ),
                  BottomNavigationBarItem(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _selectedIndex == 3 ? AppColors.primaryAccent.withOpacity(0.1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: FaIcon(
                        FontAwesomeIcons.user,
                        size: _selectedIndex == 3 ? 22 : 20,
                      ),
                    ),
                    label: 'Profile',
                  ),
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

class _GuardianDashboard extends StatelessWidget {
  final VoidCallback onChildManagement;
  final VoidCallback onAddChild;
  final VoidCallback onReportAbsence;
  final UserModel? currentUser;
  final List<ChildModel> children;
  final bool isLoadingChildren;
  final VoidCallback onRefresh;

  const _GuardianDashboard({
    required this.onChildManagement,
    required this.onAddChild,
    required this.onReportAbsence,
    required this.currentUser,
    required this.children,
    required this.isLoadingChildren,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            _buildHeaderSection(context),
            const SizedBox(height: 32),
            
            // Quick Actions Section
            _buildQuickActionsSection(context),
            const SizedBox(height: 24),
            
            // Dashboard Cards Grid
            _buildDashboardGrid(context),
          ],
        ),
      ),
    );
  }
  
  Widget _buildHeaderSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryAccent.withOpacity(0.1),
            AppColors.primaryAccent.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primaryAccent.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryAccent.withOpacity(0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const KidNektLogo(size: 40, showSubtitle: false),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good ${_getTimeOfDay()}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currentUser != null ? '${currentUser!.firstName}' : 'Guardian',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColors.primaryAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Stats Row
          Row(
            children: [
              Expanded(
                child: _buildModernStatCard(
                  context,
                  'Children',
                  '${children.length}',
                  FontAwesomeIcons.child,
                  const Color(0xFF6366F1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildModernStatCard(
                  context,
                  'Events',
                  '3',
                  FontAwesomeIcons.calendar,
                  const Color(0xFFEC4899),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildModernStatCard(
                  context,
                  'Updates',
                  '2',
                  FontAwesomeIcons.bell,
                  const Color(0xFF10B981),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  String _getTimeOfDay() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }
  
  Widget _buildModernStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: FaIcon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildQuickActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildModernActionButton(
                context,
                'Add Child',
                FontAwesomeIcons.userPlus,
                const Color(0xFF6366F1),
                onAddChild,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildModernActionButton(
                context,
                'Manage',
                FontAwesomeIcons.users,
                const Color(0xFFEC4899),
                onChildManagement,
              ),
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildModernActionButton(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: FaIcon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDashboardGrid(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dashboard',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.85,
          ),
          itemCount: _getDashboardCardData().length,
          itemBuilder: (context, index) {
            final cardData = _getDashboardCardData()[index];
            return _buildModernDashboardCard(context, cardData);
          },
        ),
      ],
    );
  }

  List<DashboardCardData> _getDashboardCardData() {
    return [
      DashboardCardData(
        title: 'Attendance',
        subtitle: 'Track daily attendance',
        value: '95%',
        icon: FontAwesomeIcons.calendarCheck,
        color: const Color(0xFF10B981),
        onTap: () {
          // Navigate to attendance screen
        },
      ),
      DashboardCardData(
        title: 'Events',
        subtitle: 'Upcoming activities',
        value: '3 New',
        icon: FontAwesomeIcons.calendar,
        color: const Color(0xFFEC4899),
        onTap: () {
          // Navigate to events screen
        },
      ),
      DashboardCardData(
        title: 'Announcements',
        subtitle: 'Important updates',
        value: '2 New',
        icon: FontAwesomeIcons.bullhorn,
        color: const Color(0xFFF59E0B),
        onTap: () {
          // Navigate to announcements screen
        },
      ),
      DashboardCardData(
        title: 'Reports',
        subtitle: 'Progress tracking',
        value: 'View',
        icon: FontAwesomeIcons.chartLine,
        color: const Color(0xFF6366F1),
        onTap: () {
          // Navigate to reports screen
        },
      ),
    ];
   }

  Widget _buildModernDashboardCard(BuildContext context, DashboardCardData cardData) {
    return GestureDetector(
      onTap: cardData.onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: cardData.color.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cardData.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: FaIcon(
                cardData.icon,
                color: cardData.color,
                size: 18,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              cardData.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              cardData.subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Text(
                  cardData.value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: cardData.color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                FaIcon(
                  FontAwesomeIcons.arrowRight,
                  color: cardData.color,
                  size: 12,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // _buildModernAttendanceCard removed - now using data-driven approach
  
  // _buildModernEventsCard removed - now using data-driven approach
  
  // _buildModernAnnouncementsCard removed - now using data-driven approach
  
  // _buildModernReportsCard removed - now using data-driven approach

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _getDashboardItems() {
    return [
      _buildQuickActionsCard(),
      _buildAttendanceCard(),
      _buildEventsCard(),
      _buildAnnouncementsCard(),
    ];
  }

  Widget _buildQuickActionsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryAccent,
            AppColors.primaryAccent.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryAccent.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const FaIcon(FontAwesomeIcons.bolt, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 12),
              const Text(
                'Quick Actions',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Add\nChild',
                  FontAwesomeIcons.userPlus,
                  Colors.white.withOpacity(0.2),
                  Colors.white,
                  onAddChild,
                  useFontAwesome: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildActionButton(
                  'Report\nAbsence',
                  FontAwesomeIcons.userClock,
                  Colors.white.withOpacity(0.2),
                  Colors.white,
                  onReportAbsence,
                  useFontAwesome: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildActionButton(
                  'Manage\nChildren',
                  FontAwesomeIcons.users,
                  Colors.white.withOpacity(0.2),
                  Colors.white,
                  onChildManagement,
                  useFontAwesome: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color bgColor, Color textColor, VoidCallback onTap, {bool useFontAwesome = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            useFontAwesome
                ? FaIcon(icon, color: textColor, size: 20)
                : Icon(icon, color: textColor, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const FaIcon(FontAwesomeIcons.graduationCap, color: Colors.green, size: 16),
              ),
              const SizedBox(width: 8),
              const Text(
                'Attendance',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (children.isEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  FaIcon(FontAwesomeIcons.circleInfo, color: Colors.blue, size: 14),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Add children to track attendance',
                      style: TextStyle(
                        color: Colors.blue,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            ...children.take(2).map((child) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.green,
                    radius: 12,
                    child: Text(
                      child.firstName[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      child.firstName,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Present',
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            )).toList(),
        ],
      ),
    );
  }

  Widget _buildEventsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const FaIcon(FontAwesomeIcons.calendarDays, color: Colors.orange, size: 16),
              ),
              const SizedBox(width: 8),
              const Text(
                'Events',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sports Day',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Tomorrow',
                  style: TextStyle(
                    color: Colors.orange,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnnouncementsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const FaIcon(FontAwesomeIcons.bullhorn, color: Colors.purple, size: 16),
              ),
              const SizedBox(width: 8),
              const Text(
                'Announcements',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                FaIcon(FontAwesomeIcons.circleInfo, color: Colors.purple, size: 14),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'School announcements will appear here',
                    style: TextStyle(
                      color: Colors.purple,
                      fontSize: 12,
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