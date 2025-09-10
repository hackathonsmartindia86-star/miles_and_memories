import 'package:flutter/material.dart';
import '../../core/theme/kerala_colors.dart';

class LoadingButton extends StatefulWidget {
  final bool isLoading;
  final VoidCallback? onPressed;
  final String text;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final TextStyle? textStyle;
  final double? elevation;
  final BorderSide? side;
  final Widget? loadingWidget;
  final Duration animationDuration;
  final bool disabled;

  const LoadingButton({
    Key? key,
    required this.isLoading,
    required this.onPressed,
    required this.text,
    this.backgroundColor,
    this.textColor,
    this.icon,
    this.height = 50.0,
    this.borderRadius = 12.0,
    this.padding,
    this.textStyle,
    this.elevation,
    this.side,
    this.loadingWidget,
    this.animationDuration = const Duration(milliseconds: 200),
    this.disabled = false,
  }) : super(key: key);

  @override
  State<LoadingButton> createState() => _LoadingButtonState();
}

class _LoadingButtonState extends State<LoadingButton>
    with TickerProviderStateMixin {
  
  late AnimationController _scaleAnimationController;
  late AnimationController _loadingAnimationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _loadingOpacityAnimation;
  late Animation<double> _textOpacityAnimation;
  
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    
    _scaleAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    
    _loadingAnimationController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.96,
    ).animate(CurvedAnimation(
      parent: _scaleAnimationController,
      curve: Curves.easeInOut,
    ));
    
    _loadingOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _loadingAnimationController,
      curve: Curves.easeInOut,
    ));
    
    _textOpacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _loadingAnimationController,
      curve: Curves.easeInOut,
    ));
    
    // Start loading animation if already loading
    if (widget.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadingAnimationController.forward();
      });
    }
  }

  @override
  void didUpdateWidget(LoadingButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.isLoading != oldWidget.isLoading) {
      if (widget.isLoading) {
        _loadingAnimationController.forward();
      } else {
        _loadingAnimationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _scaleAnimationController.dispose();
    _loadingAnimationController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (_canPress()) {
      setState(() => _isPressed = true);
      _scaleAnimationController.forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (_canPress()) {
      setState(() => _isPressed = false);
      _scaleAnimationController.reverse();
    }
  }

  void _onTapCancel() {
    if (_canPress()) {
      setState(() => _isPressed = false);
      _scaleAnimationController.reverse();
    }
  }

  bool _canPress() {
    return !widget.isLoading && !widget.disabled && widget.onPressed != null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final backgroundColor = widget.backgroundColor ?? KeralaColors.primaryGreen;
    final textColor = widget.textColor ?? Colors.white;
    final isDisabled = widget.disabled || widget.onPressed == null;
    
    return AnimatedBuilder(
      animation: Listenable.merge([_scaleAnimationController, _loadingAnimationController]),
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              boxShadow: !isDisabled && !widget.isLoading
                  ? [
                      BoxShadow(
                        color: backgroundColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: GestureDetector(
              onTapDown: _onTapDown,
              onTapUp: _onTapUp,
              onTapCancel: _onTapCancel,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDisabled 
                      ? Colors.grey[300] 
                      : backgroundColor,
                  foregroundColor: textColor,
                  elevation: widget.elevation ?? (isDisabled ? 0 : 2),
                  shadowColor: backgroundColor.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    side: widget.side ?? BorderSide.none,
                  ),
                  padding: widget.padding ?? EdgeInsets.zero,
                  minimumSize: Size(double.infinity, widget.height),
                ),
                onPressed: _canPress() ? widget.onPressed : null,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Text and icon
                    AnimatedBuilder(
                      animation: _textOpacityAnimation,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _textOpacityAnimation.value,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (widget.icon != null && !widget.isLoading) ...[
                                Icon(
                                  widget.icon,
                                  color: isDisabled ? Colors.grey[600] : textColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                              ],
                              Text(
                                widget.text,
                                style: widget.textStyle ?? TextStyle(
                                  color: isDisabled ? Colors.grey[600] : textColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    
                    // Loading indicator
                    AnimatedBuilder(
                      animation: _loadingOpacityAnimation,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _loadingOpacityAnimation.value,
                          child: widget.loadingWidget ?? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                textColor,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Success/Error state button
class StatusButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final String text;
  final ButtonStatus status;
  final Duration animationDuration;
  final double height;

  const StatusButton({
    Key? key,
    required this.onPressed,
    required this.text,
    required this.status,
    this.animationDuration = const Duration(milliseconds: 300),
    this.height = 50.0,
  }) : super(key: key);

  @override
  State<StatusButton> createState() => _StatusButtonState();
}

class _StatusButtonState extends State<StatusButton>
    with SingleTickerProviderStateMixin {
  
  late AnimationController _animationController;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    
    _updateColorAnimation();
    
    if (widget.status != ButtonStatus.idle) {
      _animationController.forward();
    }
  }

  @override
  void didUpdateWidget(StatusButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.status != oldWidget.status) {
      _updateColorAnimation();
      
      if (widget.status == ButtonStatus.idle) {
        _animationController.reverse();
      } else {
        _animationController.forward();
      }
    }
  }

  void _updateColorAnimation() {
    Color targetColor;
    switch (widget.status) {
      case ButtonStatus.loading:
        targetColor = KeralaColors.primaryGreen;
        break;
      case ButtonStatus.success:
        targetColor = Colors.green;
        break;
      case ButtonStatus.error:
        targetColor = KeralaColors.kathakaliRed;
        break;
      case ButtonStatus.idle:
      default:
        targetColor = KeralaColors.primaryGreen;
        break;
    }
    
    _colorAnimation = ColorTween(
      begin: KeralaColors.primaryGreen,
      end: targetColor,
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return LoadingButton(
          onPressed: widget.status == ButtonStatus.idle ? widget.onPressed : null,
          text: _getButtonText(),
          isLoading: widget.status == ButtonStatus.loading,
          backgroundColor: _colorAnimation.value,
          icon: _getButtonIcon(),
          height: widget.height,
        );
      },
    );
  }

  String _getButtonText() {
    switch (widget.status) {
      case ButtonStatus.loading:
        return 'Loading...';
      case ButtonStatus.success:
        return 'Success!';
      case ButtonStatus.error:
        return 'Try Again';
      case ButtonStatus.idle:
      default:
        return widget.text;
    }
  }

  IconData? _getButtonIcon() {
    switch (widget.status) {
      case ButtonStatus.success:
        return Icons.check;
      case ButtonStatus.error:
        return Icons.error_outline;
      case ButtonStatus.loading:
      case ButtonStatus.idle:
      default:
        return null;
    }
  }
}

enum ButtonStatus {
  idle,
  loading,
  success,
  error,
}

/// Outline variant of LoadingButton
class OutlineLoadingButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onPressed;
  final String text;
  final Color borderColor;
  final Color textColor;
  final IconData? icon;
  final double height;

  const OutlineLoadingButton({
    Key? key,
    required this.isLoading,
    required this.onPressed,
    required this.text,
    this.borderColor = const Color(0xFF4CAF50),
    this.textColor = const Color(0xFF4CAF50),
    this.icon,
    this.height = 50.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LoadingButton(
      isLoading: isLoading,
      onPressed: onPressed,
      text: text,
      backgroundColor: Colors.transparent,
      textColor: textColor,
      icon: icon,
      height: height,
      elevation: 0,
      side: BorderSide(
        color: borderColor,
        width: 1.5,
      ),
    );
  }
}
