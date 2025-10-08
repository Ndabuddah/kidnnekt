import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum AlertType {
  success,
  error,
  warning,
  info,
}

class ModernAlert {
  static void show({
    required BuildContext context,
    required String title,
    required String message,
    AlertType type = AlertType.info,
    Duration duration = const Duration(seconds: 4),
    VoidCallback? onTap,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;
    
    overlayEntry = OverlayEntry(
      builder: (context) => _ModernAlertWidget(
        title: title,
        message: message,
        type: type,
        onTap: onTap,
        onDismiss: () => overlayEntry.remove(),
      ),
    );
    
    overlay.insert(overlayEntry);
    
    // Auto dismiss after duration
    Future.delayed(duration, () {
      if (overlayEntry.mounted) {
        overlayEntry.remove();
      }
    });
  }
  
  // Convenience methods with human-readable messages
  static void showSuccess({
    required BuildContext context,
    required String message,
    String title = '🎉 Success!',
    VoidCallback? onTap,
  }) {
    show(
      context: context,
      title: title,
      message: message,
      type: AlertType.success,
      onTap: onTap,
    );
  }
  
  static void showError({
    required BuildContext context,
    required String message,
    String title = '😕 Oops!',
    VoidCallback? onTap,
  }) {
    show(
      context: context,
      title: title,
      message: _makeErrorHumanReadable(message),
      type: AlertType.error,
      duration: const Duration(seconds: 6), // Longer for errors
      onTap: onTap,
    );
  }
  
  static void showWarning({
    required BuildContext context,
    required String message,
    String title = '⚠️ Heads up!',
    VoidCallback? onTap,
  }) {
    show(
      context: context,
      title: title,
      message: message,
      type: AlertType.warning,
      onTap: onTap,
    );
  }
  
  static void showInfo({
    required BuildContext context,
    required String message,
    String title = 'ℹ️ Info',
    VoidCallback? onTap,
  }) {
    show(
      context: context,
      title: title,
      message: message,
      type: AlertType.info,
      onTap: onTap,
    );
  }
  
  // Convert technical error messages to human-readable ones
  static String _makeErrorHumanReadable(String error) {
    final errorLower = error.toLowerCase();
    
    if (errorLower.contains('network') || errorLower.contains('connection')) {
      return 'Please check your internet connection and try again.';
    }
    
    if (errorLower.contains('permission') || errorLower.contains('denied')) {
      return 'You don\'t have permission to perform this action. Please contact your administrator.';
    }
    
    if (errorLower.contains('email') && errorLower.contains('invalid')) {
      return 'Please enter a valid email address.';
    }
    
    if (errorLower.contains('password') && errorLower.contains('weak')) {
      return 'Your password is too weak. Please use at least 8 characters with numbers and letters.';
    }
    
    if (errorLower.contains('user') && errorLower.contains('not found')) {
      return 'We couldn\'t find an account with that email address.';
    }
    
    if (errorLower.contains('wrong-password') || errorLower.contains('invalid-credential')) {
      return 'The email or password you entered is incorrect. Please try again.';
    }
    
    if (errorLower.contains('email-already-in-use')) {
      return 'An account with this email already exists. Try signing in instead.';
    }
    
    if (errorLower.contains('too-many-requests')) {
      return 'Too many attempts. Please wait a few minutes before trying again.';
    }
    
    if (errorLower.contains('timeout')) {
      return 'The request took too long. Please try again.';
    }
    
    // If no specific pattern matches, return a generic friendly message
    return 'Something went wrong. Please try again or contact support if the problem persists.';
  }
}

class _ModernAlertWidget extends StatefulWidget {
  final String title;
  final String message;
  final AlertType type;
  final VoidCallback? onTap;
  final VoidCallback onDismiss;
  
  const _ModernAlertWidget({
    required this.title,
    required this.message,
    required this.type,
    required this.onDismiss,
    this.onTap,
  });
  
  @override
  State<_ModernAlertWidget> createState() => _ModernAlertWidgetState();
}

class _ModernAlertWidgetState extends State<_ModernAlertWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));
    
    _controller.forward();
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  Color _getBackgroundColor() {
    switch (widget.type) {
      case AlertType.success:
        return Colors.green;
      case AlertType.error:
        return Colors.red;
      case AlertType.warning:
        return Colors.orange;
      case AlertType.info:
        return AppColors.primaryAccent;
    }
  }
  
  IconData _getIcon() {
    switch (widget.type) {
      case AlertType.success:
        return Icons.check_circle;
      case AlertType.error:
        return Icons.error;
      case AlertType.warning:
        return Icons.warning;
      case AlertType.info:
        return Icons.info;
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: () {
                widget.onTap?.call();
                _dismiss();
              },
              onPanUpdate: (details) {
                if (details.delta.dy < -5) {
                  _dismiss();
                }
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getBackgroundColor(),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getIcon(),
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.message,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    IconButton(
                      onPressed: _dismiss,
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  void _dismiss() {
    _controller.reverse().then((_) {
      widget.onDismiss();
    });
  }
}