import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../theme/app_theme.dart';
import '../theme/animated_background.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  final PageController _controller = PageController();
  int _page = 0;
  double _buttonScale = 1.0;

  void _nextPage() {
    if (_page < 1) {
      _controller.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    } else {
      Navigator.pushReplacementNamed(context, '/choose_role');
    }
  }

  void _onButtonTapDown(TapDownDetails details) {
    setState(() => _buttonScale = 0.93);
  }
  void _onButtonTapUp(TapUpDetails details) {
    setState(() => _buttonScale = 1.0);
  }
  void _onButtonTapCancel() {
    setState(() => _buttonScale = 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 24),
              // Gamified progress bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Stack(
                  children: [
                    Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.secondaryAccent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      height: 10,
                      width: MediaQuery.of(context).size.width * ((_page + 1) / 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryAccent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: const [
                    _OnboardPage(
                      lottie: 'assets/lottie/mascot.json',
                      emoji: '🦸‍♂️',
                      title: 'Welcome, Game Changer!',
                      desc: 'Level 1: Connect with your school and unlock rewards for being awesome! 🎯',
                    ),
                    _OnboardPage(
                      lottie: 'assets/lottie/events.json',
                      emoji: '🏆',
                      title: 'Stay in the Loop',
                      desc: 'Level 2: Get XP for staying updated on events, detentions, and more! 🏅',
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(2, (i) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
                  width: _page == i ? 20 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _page == i ? AppColors.primaryAccent : AppColors.secondaryAccent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                )),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 32.0),
                child: GestureDetector(
                  onTapDown: _onButtonTapDown,
                  onTapUp: _onButtonTapUp,
                  onTapCancel: _onButtonTapCancel,
                  onTap: _nextPage,
                  child: AnimatedScale(
                    scale: _buttonScale,
                    duration: const Duration(milliseconds: 120),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                      decoration: BoxDecoration(
                        color: AppColors.actionButton,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.actionButton.withOpacity(0.18),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Text(
                        _page < 1 ? 'Next Level' : 'Start Adventure',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  final String lottie;
  final String emoji;
  final String title;
  final String desc;
  const _OnboardPage({required this.lottie, required this.emoji, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 160,
            child: Lottie.asset(lottie, repeat: true), // Placeholder path
          ),
          const SizedBox(height: 16),
          Text(emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.primaryAccent,
            fontWeight: FontWeight.bold,
          ), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(desc, style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.textPrimary,
          ), textAlign: TextAlign.center),
        ],
      ),
    );
  }
} 