import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class ErrorHandlerWidget extends StatelessWidget {
  final String? title;
  final String? message;
  final VoidCallback? onRetry;
  final VoidCallback? onGoBack;
  final String? retryButtonText;
  final String? backButtonText;
  final Widget? customIcon;
  final ErrorType errorType;
  final bool showRetryButton;
  final bool showBackButton;
  final EdgeInsetsGeometry? padding;

  const ErrorHandlerWidget({
    Key? key,
    this.title,
    this.message,
    this.onRetry,
    this.onGoBack,
    this.retryButtonText,
    this.backButtonText,
    this.customIcon,
    this.errorType = ErrorType.general,
    this.showRetryButton = true,
    this.showBackButton = false,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final errorConfig = _getErrorConfig();
    
    return Container(
      padding: padding ?? const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Error Icon/Animation
          _buildErrorIcon(context, errorConfig),
          const SizedBox(height: 24),
          
          // Error Title
          Text(
            title ?? errorConfig.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: errorConfig.color,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          
          // Error Message
          Text(
            message ?? errorConfig.message,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 32),
          
          // Action Buttons
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildErrorIcon(BuildContext context, ErrorConfig config) {
    if (customIcon != null) {
      return SizedBox(
        height: 120,
        width: 120,
        child: customIcon!,
      );
    }

    // Try to use Lottie animation if available
    if (config.lottieAsset != null) {
      return SizedBox(
        height: 120,
        width: 120,
        child: Lottie.asset(
          config.lottieAsset!,
          repeat: false,
          errorBuilder: (context, error, stackTrace) {
            return _buildFallbackIcon(config);
          },
        ),
      );
    }

    return _buildFallbackIcon(config);
  }

  Widget _buildFallbackIcon(ErrorConfig config) {
    return Container(
      height: 120,
      width: 120,
      decoration: BoxDecoration(
        color: config.color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        config.icon,
        size: 60,
        color: config.color,
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final buttons = <Widget>[];

    if (showBackButton && onGoBack != null) {
      buttons.add(
        OutlinedButton.icon(
          onPressed: onGoBack,
          icon: const Icon(Icons.arrow_back),
          label: Text(backButtonText ?? 'Go Back'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      );
    }

    if (showRetryButton && onRetry != null) {
      buttons.add(
        ElevatedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: Text(retryButtonText ?? 'Try Again'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      );
    }

    if (buttons.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: buttons,
    );
  }

  ErrorConfig _getErrorConfig() {
    switch (errorType) {
      case ErrorType.network:
        return ErrorConfig(
          title: 'Connection Problem',
          message: 'Please check your internet connection and try again.',
          icon: Icons.wifi_off,
          color: Colors.orange,
          lottieAsset: 'assets/animations/no_internet.json',
        );
      case ErrorType.server:
        return ErrorConfig(
          title: 'Server Error',
          message: 'Something went wrong on our end. Please try again later.',
          icon: Icons.error_outline,
          color: Colors.red,
          lottieAsset: 'assets/animations/server_error.json',
        );
      case ErrorType.notFound:
        return ErrorConfig(
          title: 'Not Found',
          message: 'The content you\'re looking for doesn\'t exist.',
          icon: Icons.search_off,
          color: Colors.grey,
          lottieAsset: 'assets/animations/not_found.json',
        );
      case ErrorType.permission:
        return ErrorConfig(
          title: 'Access Denied',
          message: 'You don\'t have permission to access this content.',
          icon: Icons.lock_outline,
          color: Colors.amber,
          lottieAsset: 'assets/animations/access_denied.json',
        );
      case ErrorType.timeout:
        return ErrorConfig(
          title: 'Request Timeout',
          message: 'The request took too long. Please try again.',
          icon: Icons.timer_off,
          color: Colors.orange,
          lottieAsset: 'assets/animations/timeout.json',
        );
      case ErrorType.validation:
        return ErrorConfig(
          title: 'Invalid Input',
          message: 'Please check your input and try again.',
          icon: Icons.warning_amber,
          color: Colors.amber,
        );
      case ErrorType.general:
      default:
        return ErrorConfig(
          title: 'Something Went Wrong',
          message: 'An unexpected error occurred. Please try again.',
          icon: Icons.error_outline,
          color: Colors.red,
          lottieAsset: 'assets/animations/error.json',
        );
    }
  }
}

class ErrorConfig {
  final String title;
  final String message;
  final IconData icon;
  final Color color;
  final String? lottieAsset;

  const ErrorConfig({
    required this.title,
    required this.message,
    required this.icon,
    required this.color,
    this.lottieAsset,
  });
}

enum ErrorType {
  general,
  network,
  server,
  notFound,
  permission,
  timeout,
  validation,
}

// Convenience widgets for common error scenarios
class NetworkErrorWidget extends StatelessWidget {
  final VoidCallback? onRetry;
  final String? customMessage;

  const NetworkErrorWidget({
    Key? key,
    this.onRetry,
    this.customMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ErrorHandlerWidget(
      errorType: ErrorType.network,
      message: customMessage,
      onRetry: onRetry,
    );
  }
}

class ServerErrorWidget extends StatelessWidget {
  final VoidCallback? onRetry;
  final String? customMessage;

  const ServerErrorWidget({
    Key? key,
    this.onRetry,
    this.customMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ErrorHandlerWidget(
      errorType: ErrorType.server,
      message: customMessage,
      onRetry: onRetry,
    );
  }
}

class NotFoundErrorWidget extends StatelessWidget {
  final VoidCallback? onGoBack;
  final String? customMessage;

  const NotFoundErrorWidget({
    Key? key,
    this.onGoBack,
    this.customMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ErrorHandlerWidget(
      errorType: ErrorType.notFound,
      message: customMessage,
      onGoBack: onGoBack,
      showRetryButton: false,
      showBackButton: true,
    );
  }
}

// Error boundary widget for catching and displaying errors
class ErrorBoundary extends StatefulWidget {
  final Widget child;
  final Widget Function(Object error, StackTrace? stackTrace)? errorBuilder;
  final void Function(Object error, StackTrace? stackTrace)? onError;

  const ErrorBoundary({
    Key? key,
    required this.child,
    this.errorBuilder,
    this.onError,
  }) : super(key: key);

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  Object? _error;
  StackTrace? _stackTrace;

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      if (widget.errorBuilder != null) {
        return widget.errorBuilder!(_error!, _stackTrace);
      }
      
      return ErrorHandlerWidget(
        title: 'Oops! Something went wrong',
        message: 'An unexpected error occurred. Please try restarting the app.',
        onRetry: () {
          setState(() {
            _error = null;
            _stackTrace = null;
          });
        },
        errorType: ErrorType.general,
      );
    }

    return widget.child;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ErrorWidget.builder = (FlutterErrorDetails details) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _error = details.exception;
            _stackTrace = details.stack;
          });
          
          widget.onError?.call(details.exception, details.stack);
        }
      });
      
      return ErrorHandlerWidget(
        title: 'Widget Error',
        message: 'A widget error occurred.',
        errorType: ErrorType.general,
      );
    };
  }
}

// Utility class for handling different types of exceptions
class ErrorHandler {
  static ErrorType getErrorType(dynamic error) {
    final errorString = error.toString().toLowerCase();
    
    if (errorString.contains('socket') || 
        errorString.contains('network') ||
        errorString.contains('connection')) {
      return ErrorType.network;
    }
    
    if (errorString.contains('timeout')) {
      return ErrorType.timeout;
    }
    
    if (errorString.contains('permission') ||
        errorString.contains('unauthorized') ||
        errorString.contains('forbidden')) {
      return ErrorType.permission;
    }
    
    if (errorString.contains('not found') ||
        errorString.contains('404')) {
      return ErrorType.notFound;
    }
    
    if (errorString.contains('server') ||
        errorString.contains('500') ||
        errorString.contains('502') ||
        errorString.contains('503')) {
      return ErrorType.server;
    }
    
    if (errorString.contains('validation') ||
        errorString.contains('invalid')) {
      return ErrorType.validation;
    }
    
    return ErrorType.general;
  }
  
  static String getUserFriendlyMessage(dynamic error) {
    final errorType = getErrorType(error);
    
    switch (errorType) {
      case ErrorType.network:
        return 'Please check your internet connection and try again.';
      case ErrorType.server:
        return 'Our servers are experiencing issues. Please try again later.';
      case ErrorType.timeout:
        return 'The request took too long. Please try again.';
      case ErrorType.permission:
        return 'You don\'t have permission to perform this action.';
      case ErrorType.notFound:
        return 'The requested content could not be found.';
      case ErrorType.validation:
        return 'Please check your input and try again.';
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }
}