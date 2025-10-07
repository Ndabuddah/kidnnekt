import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../theme/app_theme.dart';

class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? lottieAsset;
  final IconData? icon;
  final String? actionText;
  final VoidCallback? onAction;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;

  const EmptyStateWidget({
    Key? key,
    required this.title,
    required this.subtitle,
    this.lottieAsset,
    this.icon,
    this.actionText,
    this.onAction,
    this.backgroundColor,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animation or Icon
          if (lottieAsset != null)
            SizedBox(
              height: 120,
              width: 120,
              child: Lottie.asset(
                lottieAsset!,
                fit: BoxFit.contain,
                repeat: true,
              ),
            )
          else if (icon != null)
            Container(
              height: 80,
              width: 80,
              decoration: BoxDecoration(
                color: AppColors.primaryAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Icon(
                icon,
                size: 40,
                color: AppColors.primaryAccent,
              ),
            ),
          
          const SizedBox(height: 24),
          
          // Title
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 12),
          
          // Subtitle
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          
          // Action Button
          if (actionText != null && onAction != null) ...[
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  actionText!,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Predefined empty states for common scenarios
class EmptyStates {
  static Widget noEvents({
    VoidCallback? onCreateEvent,
  }) {
    return EmptyStateWidget(
      title: 'No Events Yet',
      subtitle: 'There are no upcoming events at this time. Check back later for updates!',
      lottieAsset: 'assets/lottie/events.json',
      actionText: onCreateEvent != null ? 'Create Event' : null,
      onAction: onCreateEvent,
    );
  }

  static Widget noNotifications() {
    return EmptyStateWidget(
      title: 'All Caught Up!',
      subtitle: 'You have no new notifications. We\'ll let you know when something important happens.',
      icon: Icons.notifications_none,
    );
  }

  static Widget noChildren({
    VoidCallback? onAddChild,
  }) {
    return EmptyStateWidget(
      title: 'No Children Added',
      subtitle: 'Add your children to start managing their school activities and stay connected.',
      lottieAsset: 'assets/lottie/parent.json',
      actionText: onAddChild != null ? 'Add Child' : null,
      onAction: onAddChild,
    );
  }

  static Widget noStaffRequests() {
    return EmptyStateWidget(
      title: 'No Staff Requests',
      subtitle: 'There are currently no pending staff requests to review.',
      icon: Icons.people_outline,
    );
  }

  static Widget error({
    required String message,
    VoidCallback? onRetry,
  }) {
    return EmptyStateWidget(
      title: 'Oops! Something went wrong',
      subtitle: message,
      icon: Icons.error_outline,
      actionText: onRetry != null ? 'Try Again' : null,
      onAction: onRetry,
      backgroundColor: Colors.red.withOpacity(0.05),
    );
  }

  static Widget loading() {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
            color: AppColors.primaryAccent,
            strokeWidth: 3,
          ),
          const SizedBox(height: 24),
          Text(
            'Loading...',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}