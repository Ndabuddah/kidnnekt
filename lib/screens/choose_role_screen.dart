import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../theme/app_theme.dart';
import '../theme/animated_background.dart';

class ChooseRoleScreen extends StatefulWidget {
  const ChooseRoleScreen({Key? key}) : super(key: key);

  @override
  State<ChooseRoleScreen> createState() => _ChooseRoleScreenState();
}

class _ChooseRoleScreenState extends State<ChooseRoleScreen> {
  bool _showConfetti = false;
  String? _selectedRole;

  void _selectRole(String role) async {
    setState(() {
      _selectedRole = role;
      _showConfetti = true;
    });
    await Future.delayed(const Duration(milliseconds: 1200));
    setState(() => _showConfetti = false);
    Navigator.pushReplacementNamed(context, '/auth', arguments: role);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: Stack(
          children: [
            Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: const Text('Choose Your Role'),
                centerTitle: true,
              ),
              body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Who are you?', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.primaryAccent,
                      fontWeight: FontWeight.bold,
                    ), textAlign: TextAlign.center),
                    const SizedBox(height: 32),
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _AnimatedRoleCard(
                              lottie: 'assets/lottie/mascot.json',
                              label: 'School',
                              color: AppColors.primaryAccent,
                              onTap: () => _selectRole('school'),
                              selected: _selectedRole == 'school',
                            ),
                            _AnimatedRoleCard(
                              lottie: 'assets/lottie/parent.json',
                              label: 'Guardian',
                              color: AppColors.actionButton,
                              onTap: () => _selectRole('parent'),
                              selected: _selectedRole == 'parent',
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Center(
                          child: _AnimatedRoleCard(
                            lottie: 'assets/lottie/mascot.json', // Using same lottie for now
                            label: 'Staff',
                            color: AppColors.secondaryAccent,
                            onTap: () => _selectRole('staff'),
                            selected: _selectedRole == 'staff',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text('Pick your adventure! 🎲', style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 18,
                    ), textAlign: TextAlign.center),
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
      ),
    );
  }
}

class _AnimatedRoleCard extends StatefulWidget {
  final String lottie;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool selected;
  const _AnimatedRoleCard({required this.lottie, required this.label, required this.color, required this.onTap, required this.selected});

  @override
  State<_AnimatedRoleCard> createState() => _AnimatedRoleCardState();
}

class _AnimatedRoleCardState extends State<_AnimatedRoleCard> with SingleTickerProviderStateMixin {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails details) {
    setState(() => _scale = 0.93);
  }
  void _onTapUp(TapUpDetails details) {
    setState(() => _scale = 1.0);
  }
  void _onTapCancel() {
    setState(() => _scale = 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: 120,
          height: 170,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: widget.color, width: 2),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.10),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 70,
                child: Lottie.asset(widget.lottie, repeat: true),
              ),
              const SizedBox(height: 12),
              Text(widget.label, style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: widget.color,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              )),
              if (widget.selected)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Icon(Icons.emoji_events, color: widget.color, size: 28),
                ),
            ],
          ),
        ),
      ),
    );
  }
}