import 'package:flutter/material.dart';
import 'dart:math';
import 'app_theme.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  const AnimatedBackground({Key? key, required this.child}) : super(key: key);

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.background,
                    AppColors.primaryAccent.withOpacity(0.2 + 0.6 * t),
                    AppColors.actionButton.withOpacity(0.1 + 0.5 * (1 - t)),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            // Floating shapes
            Positioned(
              top: 60 + 30 * sin(2 * pi * t),
              left: 40 + 20 * cos(2 * pi * t),
              child: _FloatingShape(color: AppColors.primaryAccent.withOpacity(0.18), size: 80),
            ),
            Positioned(
              bottom: 80 + 20 * cos(2 * pi * t),
              right: 30 + 30 * sin(2 * pi * t),
              child: _FloatingShape(color: AppColors.actionButton.withOpacity(0.18), size: 60),
            ),
            Positioned(
              top: 180 + 40 * cos(2 * pi * t),
              right: 80 + 20 * sin(2 * pi * t),
              child: _FloatingShape(color: AppColors.highlightInfo.withOpacity(0.18), size: 50),
            ),
            widget.child,
          ],
        );
      },
    );
  }
}

class _FloatingShape extends StatelessWidget {
  final Color color;
  final double size;
  const _FloatingShape({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
    );
  }
} 