import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../theme/app_theme.dart';
import '../../theme/animated_background.dart';
import '../../widgets/kidnekt_logo.dart';
import '../../widgets/enhanced_drawer.dart';
import '../event/event_creation_screen.dart';
import '../staff_requests_screen.dart';

class SchoolHomeScreen extends StatefulWidget {
  const SchoolHomeScreen({Key? key}) : super(key: key);

  @override
  State<SchoolHomeScreen> createState() => _SchoolHomeScreenState();
}

class _SchoolHomeScreenState extends State<SchoolHomeScreen> {
  int _selectedIndex = 0;
  int _xp = 150;
  int _xpMax = 200;
  List<String> _badges = ['Event Master', 'Communication Pro'];
  bool _showConfetti = false;

  void _onNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _logout() {
    Navigator.pushReplacementNamed(context, '/auth', arguments: 'school');
  }

  void _gainXP() async {
    setState(() {
      _xp += 25;
      if (_xp > _xpMax) {
        _xp = _xp - _xpMax;
        _showConfetti = true;
        _badges.add('Super Educator!');
      }
    });
    if (_showConfetti) {
      await Future.delayed(const Duration(milliseconds: 1200));
      setState(() => _showConfetti = false);
    }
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
    final screens = [
      _SchoolDashboard(
        xp: _xp,
        xpMax: _xpMax,
        badges: _badges,
        onGainXP: _gainXP,
      ),
      _SchoolEventsScreen(),
      _SchoolNotificationsScreen(),
      _SchoolProfileScreen(onLogout: _logout, badges: _badges),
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
              role: 'school',
              onLogout: _logout,
              badges: _badges,
              onThemeToggle: _onThemeToggle,
              onGuardianManagement: _onEventCreation, // For school, this will be event creation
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

class _SchoolDashboard extends StatelessWidget {
  final int xp;
  final int xpMax;
  final List<String> badges;
  final VoidCallback onGainXP;

  const _SchoolDashboard({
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
              Text('School Administrator', style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
    );
  }
}

class _SchoolEventsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final events = [
      {'title': 'Sports Day', 'desc': 'All students participate', 'date': '2024-06-10', 'status': 'active'},
      {'title': 'Detention Notice', 'desc': 'John Doe - Grade 5', 'date': '2024-06-12', 'status': 'pending'},
      {'title': 'Art Exhibition', 'desc': 'Grade 7 & 8', 'date': '2024-06-15', 'status': 'draft'},
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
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
        ...events.map((e) => AnimatedContainer(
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
                  color: e['status'] == 'active' ? AppColors.actionButton.withOpacity(0.1) : 
                         e['status'] == 'pending' ? Colors.orange.withOpacity(0.1) : AppColors.secondaryAccent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  e['status'] == 'active' ? Icons.check_circle : 
                  e['status'] == 'pending' ? Icons.schedule : Icons.edit,
                  color: e['status'] == 'active' ? AppColors.actionButton : 
                         e['status'] == 'pending' ? Colors.orange : AppColors.textSecondary,
                ),
              ),
              title: Text(e['title']!, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
              subtitle: Text(e['desc']!, style: Theme.of(context).textTheme.bodyLarge),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(e['date']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(e['status']!, style: TextStyle(
                    color: e['status'] == 'active' ? AppColors.actionButton : 
                           e['status'] == 'pending' ? Colors.orange : AppColors.textSecondary,
                    fontSize: 12,
                  )),
                ],
              ),
            ),
          ),
        )),
      ],
    );
  }
}

class _SchoolNotificationsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final notifications = [
      {'msg': 'Event created successfully', 'date': '2024-06-08', 'type': 'success'},
      {'msg': '5 parents notified about detention', 'date': '2024-06-12', 'type': 'info'},
      {'msg': 'New parent registration', 'date': '2024-06-10', 'type': 'info'},
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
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
        ...notifications.map((n) => AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.only(bottom: 16),
          child: Card(
            color: n['type'] == 'success' ? AppColors.actionButton.withOpacity(0.1) : AppColors.highlightInfo,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            elevation: 4,
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: n['type'] == 'success' ? AppColors.actionButton.withOpacity(0.2) : AppColors.primaryAccent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  n['type'] == 'success' ? Icons.check_circle : Icons.info,
                  color: n['type'] == 'success' ? AppColors.actionButton : AppColors.primaryAccent,
                ),
              ),
              title: Text(n['msg']!, style: Theme.of(context).textTheme.bodyLarge),
              trailing: Text(n['date']!, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        )).toList(),
      ],
    );
  }
}

class _SchoolProfileScreen extends StatelessWidget {
  final VoidCallback onLogout;
  final List<String> badges;

  const _SchoolProfileScreen({required this.onLogout, required this.badges});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const KidNektLogo(size: 100, showSubtitle: false),
          const SizedBox(height: 24),
          Text('School Profile', style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.primaryAccent,
            fontWeight: FontWeight.bold,
          )),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            children: badges.map((b) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Chip(
                label: Text(b, style: const TextStyle(fontWeight: FontWeight.bold)),
                backgroundColor: AppColors.highlightInfo,
                avatar: const Icon(Icons.emoji_events, color: AppColors.primaryAccent, size: 18),
              ),
            )).toList(),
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