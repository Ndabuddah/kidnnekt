import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class KidNektLogo extends StatelessWidget {
  final double size;
  final bool showSubtitle;
  final Color? textColor;
  final Color? subtitleColor;
  
  const KidNektLogo({
    Key? key,
    this.size = 120,
    this.showSubtitle = true,
    this.textColor,
    this.subtitleColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo Icon
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.primaryAccent.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primaryAccent,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryAccent.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: ClipOval(
              child: Image.asset(
                'assets/lottie/icons/logo1.png',
                width: size * 0.7,
                height: size * 0.7,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // App Name
        Text(
          'KidNekt',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: textColor ?? AppColors.primaryAccent,
            fontWeight: FontWeight.bold,
            fontSize: size * 0.3,
            letterSpacing: 1.2,
          ),
        ),
        if (showSubtitle) ...[
          const SizedBox(height: 8),
          Text(
            'Connecting Schools & Parents',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: subtitleColor ?? AppColors.textSecondary,
              fontSize: size * 0.15,
            ),
          ),
        ],
      ],
    );
  }
}

class KidNektLogoSmall extends StatelessWidget {
  final double size;
  final Color? color;
  
  const KidNektLogoSmall({
    Key? key,
    this.size = 40,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: (color ?? AppColors.primaryAccent).withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: color ?? AppColors.primaryAccent,
              width: 2,
            ),
          ),
          child: Center(
            child: ClipOval(
              child: Image.asset(
                'assets/lottie/icons/logo1.png',
                width: size * 0.7,
                height: size * 0.7,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'KidNekt',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: color ?? AppColors.primaryAccent,
            fontWeight: FontWeight.bold,
            fontSize: size * 0.4,
          ),
        ),
      ],
    );
  }
}