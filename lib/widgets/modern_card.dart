import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum CardVariant {
  elevated,
  outlined,
  filled,
  glass,
}

enum CardSize {
  small,
  medium,
  large,
}

class ModernCard extends StatefulWidget {
  final Widget child;
  final CardVariant variant;
  final CardSize size;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final bool isHoverable;
  final double? width;
  final double? height;
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;

  const ModernCard({
    Key? key,
    required this.child,
    this.variant = CardVariant.elevated,
    this.size = CardSize.medium,
    this.backgroundColor,
    this.borderColor,
    this.onTap,
    this.margin,
    this.padding,
    this.isHoverable = true,
    this.width,
    this.height,
    this.title,
    this.titleWidget,
    this.actions, required Color color,
  }) : super(key: key);

  @override
  State<ModernCard> createState() => _ModernCardState();
}

class _ModernCardState extends State<ModernCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _elevationAnimation;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _elevationAnimation = Tween<double>(
      begin: _getBaseElevation(),
      end: _getBaseElevation() + 4,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  double _getBaseElevation() {
    switch (widget.variant) {
      case CardVariant.elevated:
        return widget.size == CardSize.small ? 2 : widget.size == CardSize.medium ? 4 : 6;
      case CardVariant.outlined:
      case CardVariant.filled:
        return 0;
      case CardVariant.glass:
        return 8;
    }
  }

  Color _getBackgroundColor() {
    if (widget.backgroundColor != null) {
      return widget.backgroundColor!;
    }
    
    switch (widget.variant) {
      case CardVariant.elevated:
      case CardVariant.outlined:
        return Colors.white;
      case CardVariant.filled:
        return AppColors.highlightInfo;
      case CardVariant.glass:
        return Colors.white.withOpacity(0.8);
    }
  }

  BorderSide? _getBorder() {
    switch (widget.variant) {
      case CardVariant.outlined:
        return BorderSide(
          color: widget.borderColor ?? AppColors.textSecondary.withOpacity(0.2),
          width: 1,
        );
      default:
        return null;
    }
  }

  EdgeInsetsGeometry _getPadding() {
    if (widget.padding != null) {
      return widget.padding!;
    }
    
    switch (widget.size) {
      case CardSize.small:
        return const EdgeInsets.all(12);
      case CardSize.medium:
        return const EdgeInsets.all(16);
      case CardSize.large:
        return const EdgeInsets.all(24);
    }
  }

  double _getBorderRadius() {
    switch (widget.size) {
      case CardSize.small:
        return 12;
      case CardSize.medium:
        return 16;
      case CardSize.large:
        return 20;
    }
  }

  void _onHover(bool isHovered) {
    if (!widget.isHoverable) return;
    
    setState(() {
      _isHovered = isHovered;
    });
    
    if (isHovered) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isHoverable ? _scaleAnimation.value : 1.0,
          child: Container(
            margin: widget.margin,
            width: widget.width,
            height: widget.height,
            child: MouseRegion(
              onEnter: (_) => _onHover(true),
              onExit: (_) => _onHover(false),
              child: Material(
                elevation: widget.variant == CardVariant.glass
                    ? 0
                    : _elevationAnimation.value,
                borderRadius: BorderRadius.circular(_getBorderRadius()),
                color: Colors.transparent,
                child: Container(
                  decoration: BoxDecoration(
                    color: _getBackgroundColor(),
                    borderRadius: BorderRadius.circular(_getBorderRadius()),
                    border: _getBorder() != null
                        ? Border.fromBorderSide(_getBorder()!)
                        : null,
                    boxShadow: widget.variant == CardVariant.glass
                        ? [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ]
                        : null,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(_getBorderRadius()),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: widget.onTap,
                        borderRadius: BorderRadius.circular(_getBorderRadius()),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header with title and actions
                            if (widget.title != null || widget.titleWidget != null || widget.actions != null)
                              Container(
                                padding: EdgeInsets.only(
                                  left: _getPadding().horizontal / 2,
                                  right: _getPadding().horizontal / 2,
                                  top: _getPadding().vertical / 2,
                                  bottom: 8,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: widget.titleWidget ??
                                          (widget.title != null
                                              ? Text(
                                                  widget.title!,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleLarge
                                                      ?.copyWith(
                                                        color: AppColors.textPrimary,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                )
                                              : const SizedBox.shrink()),
                                    ),
                                    if (widget.actions != null)
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: widget.actions!,
                                      ),
                                  ],
                                ),
                              ),
                            
                            // Content
                            Flexible(
                              child: Container(
                                padding: _getPadding(),
                                width: double.infinity,
                                child: widget.child,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Convenience constructors for common card types
class InfoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color? iconColor;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;

  const InfoCard({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.iconColor,
    this.onTap,
    this.margin,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      color: Colors.white,
      onTap: onTap,
      margin: margin,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: (iconColor ?? AppColors.primaryAccent).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: iconColor ?? AppColors.primaryAccent,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.arrow_forward_ios,
              color: AppColors.textSecondary,
              size: 16,
            ),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? color;
  final String? subtitle;
  final VoidCallback? onTap;

  const StatCard({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    this.color,
    this.subtitle,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cardColor = color ?? AppColors.primaryAccent;
    
    return ModernCard(
      color: cardColor.withOpacity(0.1),
      onTap: onTap,
      variant: CardVariant.filled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: cardColor,
                size: 24,
              ),
              const Spacer(),
              if (onTap != null)
                Icon(
                  Icons.more_vert,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: cardColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}