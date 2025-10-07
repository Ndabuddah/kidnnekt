import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../theme/app_theme.dart';
import '../theme/animated_background.dart';
import '../widgets/kidnekt_logo.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
    _checkAuthState();
  }

  Future<void> _checkAuthState() async {
    // Wait for animation to complete
    await Future.delayed(const Duration(seconds: 3));
    
    try {
      final user = _authService.currentUser;
      if (user != null) {
        // User is logged in, get user data and navigate to appropriate home
        final userData = await _authService.getCurrentUserData();
        if (userData != null) {
          String roleString;
          switch (userData.role) {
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
        } else {
          // User data not found, navigate to auth
          Navigator.pushReplacementNamed(context, '/auth');
        }
      } else {
        // User is not logged in, navigate to onboarding
        Navigator.pushReplacementNamed(context, '/onboarding');
      }
    } catch (e) {
      // Error checking auth state, navigate to onboarding
      Navigator.pushReplacementNamed(context, '/onboarding');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const KidNektLogo(size: 140),
                const SizedBox(height: 32),
                Text(
                  'Let\'s make school fun! 🎮',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryAccent),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}