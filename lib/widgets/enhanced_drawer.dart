import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'kidnekt_logo.dart';

class EnhancedDrawer extends StatelessWidget {
  final String role;
  final VoidCallback onLogout;
  final List<String> badges;
  final VoidCallback onThemeToggle;
  final VoidCallback onGuardianManagement;
  final VoidCallback onSettings;
  final VoidCallback onSupport;
  final VoidCallback onAbout;
  final VoidCallback onPrivacyPolicy;

  const EnhancedDrawer({
    Key? key,
    required this.role,
    required this.onLogout,
    required this.badges,
    required this.onThemeToggle,
    required this.onGuardianManagement,
    required this.onSettings,
    required this.onSupport,
    required this.onAbout,
    required this.onPrivacyPolicy,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Header
          Container(
            height: 200,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryAccent,
                  AppColors.primaryAccent.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const KidNektLogoSmall(size: 48, color: Colors.white),
                    const SizedBox(height: 12),
                    Text(
                      role == 'school' ? 'School Administrator' : 'Super Guardian',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: badges.take(3).map((b) => const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2),
                        child: Icon(Icons.emoji_events, color: Colors.yellow, size: 18),
                      )).toList(),
                    ),
                    if (badges.length > 3)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '+${badges.length - 3} more',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // Quick Actions Section
                _buildSectionHeader('Quick Actions'),
                _buildMenuItem(
                  icon: Icons.dashboard,
                  title: 'Dashboard',
                  onTap: () => Navigator.pop(context),
                ),
                if (role == 'parent') _buildMenuItem(
                  icon: Icons.people,
                  title: 'Guardian Management',
                  subtitle: 'Add drivers, helpers, nannies',
                  onTap: () {
                    Navigator.pop(context);
                    onGuardianManagement();
                  },
                ),
                if (role == 'school') _buildMenuItem(
                  icon: Icons.event,
                  title: 'Create Event',
                  subtitle: 'Notify parents about activities',
                  onTap: () {
                    Navigator.pop(context);
                    onGuardianManagement(); // For school, this navigates to event creation
                  },
                ),

                const Divider(height: 32),

                // App Settings Section
                _buildSectionHeader('App Settings'),
                _buildMenuItem(
                  icon: Icons.brightness_6,
                  title: 'Theme',
                  subtitle: 'Light/Dark mode',
                  onTap: () {
                    Navigator.pop(context);
                    onThemeToggle();
                  },
                ),
                _buildMenuItem(
                  icon: Icons.settings,
                  title: 'Settings',
                  subtitle: 'App preferences',
                  onTap: () {
                    Navigator.pop(context);
                    onSettings();
                  },
                ),
                _buildMenuItem(
                  icon: Icons.notifications,
                  title: 'Notifications',
                  subtitle: 'Manage alerts',
                  onTap: () {
                    Navigator.pop(context);
                    // TODO: Navigate to notifications settings
                  },
                ),

                const Divider(height: 32),

                // Support Section
                _buildSectionHeader('Support & Info'),
                _buildMenuItem(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  subtitle: 'Get assistance',
                  onTap: () {
                    Navigator.pop(context);
                    onSupport();
                  },
                ),
                _buildMenuItem(
                  icon: Icons.info_outline,
                  title: 'About KidNekt',
                  subtitle: 'App information',
                  onTap: () {
                    Navigator.pop(context);
                    onAbout();
                  },
                ),
                _buildMenuItem(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  subtitle: 'Data protection',
                  onTap: () {
                    Navigator.pop(context);
                    onPrivacyPolicy();
                  },
                ),
                _buildMenuItem(
                  icon: Icons.description_outlined,
                  title: 'Terms of Service',
                  subtitle: 'Usage terms',
                  onTap: () {
                    Navigator.pop(context);
                    // TODO: Navigate to terms
                  },
                ),

                const Divider(height: 32),

                // Account Section
                _buildSectionHeader('Account'),
                _buildMenuItem(
                  icon: Icons.person_outline,
                  title: 'Profile',
                  subtitle: 'View your profile',
                  onTap: () {
                    Navigator.pop(context);
                    // TODO: Navigate to profile
                  },
                ),
                _buildMenuItem(
                  icon: Icons.logout,
                  title: 'Logout',
                  subtitle: 'Sign out of account',
                  onTap: () {
                    Navigator.pop(context);
                    onLogout();
                  },
                  isDestructive: true,
                ),
              ],
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  'KidNekt v1.0.0',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Connecting Schools & Parents',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: AppColors.primaryAccent,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDestructive 
              ? Colors.red.withOpacity(0.1)
              : AppColors.primaryAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: isDestructive ? Colors.red : AppColors.primaryAccent,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isDestructive ? Colors.red : AppColors.textPrimary,
        ),
      ),
      subtitle: subtitle != null ? Text(
        subtitle,
        style: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
        ),
      ) : null,
      onTap: onTap,
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
    );
  }
} 