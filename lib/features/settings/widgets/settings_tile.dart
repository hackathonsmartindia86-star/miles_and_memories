import 'package:flutter/material.dart';
import '../../../core/theme/kerala_colors.dart';

class SettingsTile extends StatefulWidget {
  final String title;
  final String? subtitle;
  final IconData leading;
  final Color? leadingColor;
  final Color? titleColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const SettingsTile({
    Key? key,
    required this.title,
    this.subtitle,
    required this.leading,
    this.leadingColor,
    this.titleColor,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.padding,
    this.margin,
  }) : super(key: key);

  @override
  State<SettingsTile> createState() => _SettingsTileState();
}

class _SettingsTileState extends State<SettingsTile>
    with SingleTickerProviderStateMixin {
  
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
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

  void _handleTapDown(TapDownDetails details) {
    if (widget.enabled && widget.onTap != null) {
      setState(() => _isPressed = true);
      _animationController.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.enabled && widget.onTap != null) {
      setState(() => _isPressed = false);
      _animationController.reverse();
    }
  }

  void _handleTapCancel() {
    if (widget.enabled && widget.onTap != null) {
      setState(() => _isPressed = false);
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final leadingColor = widget.leadingColor ?? KeralaColors.primaryGreen;
    final titleColor = widget.titleColor ?? (widget.enabled ? Colors.black87 : Colors.grey[400]);
    
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            margin: widget.margin ?? EdgeInsets.zero,
            decoration: BoxDecoration(
              color: _isPressed 
                  ? Colors.grey[50] 
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.enabled ? widget.onTap : null,
                onTapDown: _handleTapDown,
                onTapUp: _handleTapUp,
                onTapCancel: _handleTapCancel,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: widget.padding ?? const EdgeInsets.symmetric(
                    horizontal: 0,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      // Leading Icon
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: widget.enabled 
                              ? leadingColor.withOpacity(0.1)
                              : Colors.grey[100],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          widget.leading,
                          color: widget.enabled 
                              ? leadingColor 
                              : Colors.grey[400],
                          size: 20,
                        ),
                      ),
                      
                      const SizedBox(width: 12),
                      
                      // Title and Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: titleColor,
                              ),
                            ),
                            
                            if (widget.subtitle != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                widget.subtitle!,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: widget.enabled 
                                      ? Colors.grey[600] 
                                      : Colors.grey[400],
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      
                      // Trailing Widget
                      if (widget.trailing != null) ...[
                        const SizedBox(width: 8),
                        widget.trailing!,
                      ],
                    ],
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

/// Settings Tile with Switch
class SettingsSwitchTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData leading;
  final Color? leadingColor;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool enabled;

  const SettingsSwitchTile({
    Key? key,
    required this.title,
    this.subtitle,
    required this.leading,
    this.leadingColor,
    required this.value,
    this.onChanged,
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      title: title,
      subtitle: subtitle,
      leading: leading,
      leadingColor: leadingColor,
      enabled: enabled,
      trailing: Switch(
        value: value,
        onChanged: enabled ? onChanged : null,
        activeColor: KeralaColors.primaryGreen,
      ),
      onTap: enabled ? () => onChanged?.call(!value) : null,
    );
  }
}

/// Settings Tile with Radio Selection
class SettingsRadioTile<T> extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData leading;
  final Color? leadingColor;
  final T value;
  final T groupValue;
  final ValueChanged<T?>? onChanged;
  final bool enabled;

  const SettingsRadioTile({
    Key? key,
    required this.title,
    this.subtitle,
    required this.leading,
    this.leadingColor,
    required this.value,
    required this.groupValue,
    this.onChanged,
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      title: title,
      subtitle: subtitle,
      leading: leading,
      leadingColor: leadingColor,
      enabled: enabled,
      trailing: Radio<T>(
        value: value,
        groupValue: groupValue,
        onChanged: enabled ? onChanged : null,
        activeColor: KeralaColors.primaryGreen,
      ),
      onTap: enabled ? () => onChanged?.call(value) : null,
    );
  }
}

/// Settings Tile with Checkbox
class SettingsCheckboxTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData leading;
  final Color? leadingColor;
  final bool value;
  final ValueChanged<bool?>? onChanged;
  final bool enabled;

  const SettingsCheckboxTile({
    Key? key,
    required this.title,
    this.subtitle,
    required this.leading,
    this.leadingColor,
    required this.value,
    this.onChanged,
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      title: title,
      subtitle: subtitle,
      leading: leading,
      leadingColor: leadingColor,
      enabled: enabled,
      trailing: Checkbox(
        value: value,
        onChanged: enabled ? onChanged : null,
        activeColor: KeralaColors.primaryGreen,
      ),
      onTap: enabled ? () => onChanged?.call(!value) : null,
    );
  }
}

/// Settings Tile with custom trailing widget
class SettingsCustomTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData leading;
  final Color? leadingColor;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool enabled;

  const SettingsCustomTile({
    Key? key,
    required this.title,
    this.subtitle,
    required this.leading,
    this.leadingColor,
    required this.trailing,
    this.onTap,
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      title: title,
      subtitle: subtitle,
      leading: leading,
      leadingColor: leadingColor,
      trailing: trailing,
      onTap: onTap,
      enabled: enabled,
    );
  }
}
