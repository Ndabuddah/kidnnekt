import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/animated_background.dart';
import '../widgets/kidnekt_logo.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'About KidNekt',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              
              // App Logo and Name
              const KidNektLogo(size: 120),
              const SizedBox(height: 24),
              
              const Text(
                'KidNekt',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              
              Text(
                'Child Management System',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 32),
              
              // App Information
              _buildInfoCard(
                'App Information',
                [
                  _buildInfoRow('Version', '1.0.0'),
                  _buildInfoRow('Build', '100'),
                  _buildInfoRow('Release Date', 'December 2024'),
                  _buildInfoRow('Platform', 'iOS & Android'),
                ],
              ),
              const SizedBox(height: 24),
              
              // About Section
              _buildInfoCard(
                'About KidNekt',
                [
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'KidNekt is a comprehensive child management system designed to connect guardians, schools, and staff in a seamless digital environment.',
                      style: TextStyle(
                        color: Colors.white,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Features Section
              _buildInfoCard(
                'Key Features',
                [
                  _buildFeatureItem(Icons.child_care, 'Child Management'),
                  _buildFeatureItem(Icons.school, 'School Integration'),
                  _buildFeatureItem(Icons.people, 'Guardian Network'),
                  _buildFeatureItem(Icons.event, 'Event Tracking'),
                  _buildFeatureItem(Icons.notifications, 'Real-time Notifications'),
                  _buildFeatureItem(Icons.security, 'Secure Communication'),
                ],
              ),
              const SizedBox(height: 24),
              
              // Contact Information
              _buildInfoCard(
                'Contact Information',
                [
                  _buildContactItem(Icons.email, 'support@kidnekt.com'),
                  _buildContactItem(Icons.phone, '+1 (555) 123-4567'),
                  _buildContactItem(Icons.web, 'www.kidnekt.com'),
                  _buildContactItem(Icons.location_on, 'San Francisco, CA'),
                ],
              ),
              const SizedBox(height: 24),
              
              // Legal Section
              _buildInfoCard(
                'Legal',
                [
                  _buildLegalItem('Privacy Policy', () => _showPrivacyPolicy(context)),
                  _buildLegalItem('Terms of Service', () => _showTermsOfService(context)),
                  _buildLegalItem('Open Source Licenses', () => _showLicenses(context)),
                ],
              ),
              const SizedBox(height: 24),
              
              // Credits
              _buildInfoCard(
                'Credits',
                [
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Developed with ❤️ by the KidNekt Team',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '© 2024 KidNekt. All rights reserved.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String feature) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primaryAccent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryAccent,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            feature,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String info) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.primaryAccent,
            size: 18,
          ),
          const SizedBox(width: 12),
          Text(
            info,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalItem(String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.white.withOpacity(0.5),
              size: 14,
            ),
          ],
        ),
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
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

  void _showTermsOfService(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Text(
            'This is where the Terms of Service content would be displayed. '
            'It would include the legal agreement between KidNekt and its users, '
            'outlining the rules, responsibilities, and limitations of service usage.',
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

  void _showLicenses(BuildContext context) {
    showLicensePage(
      context: context,
      applicationName: 'KidNekt',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2024 KidNekt. All rights reserved.',
    );
  }
}