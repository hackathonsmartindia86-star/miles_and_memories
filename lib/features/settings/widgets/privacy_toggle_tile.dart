import 'package:flutter/material.dart';
import '../../../core/theme/kerala_colors.dart';

class PrivacyToggleTile extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;
  final bool showWarning;
  final String? warningMessage;

  const PrivacyToggleTile({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.showWarning = false,
    this.warningMessage,
  }) : super(key: key);

  @override
  State<PrivacyToggleTile> createState() => _PrivacyToggleTileState();
}

class _PrivacyToggleTileState extends State<PrivacyToggleTile>
    with SingleTickerProviderStateMixin {
  
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _colorAnimation = ColorTween(
      begin: Colors.transparent,
      end: widget.iconColor.withOpacity(0.05),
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

  void _handleToggle() {
    if (!widget.enabled) return;
    
    // Show warning dialog for sensitive privacy settings
    if (widget.showWarning && !widget.value) {
      _showPrivacyWarningDialog();
      return;
    }
    
    _animateToggle();
    widget.onChanged(!widget.value);
  }

  void _animateToggle() {
    _animationController.forward().then((_) {
      _animationController.reverse();
    });
  }

  void _showPrivacyWarningDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_outlined,
              color: KeralaColors.kathakaliRed,
            ),
            const SizedBox(width: 8),
            const Text('Privacy Warning'),
          ],
        ),
        content: Text(
          widget.warningMessage ?? 
          'Enabling this setting may reduce your privacy. Are you sure you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _animateToggle();
              widget.onChanged(!widget.value);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: KeralaColors.kathakaliRed,
            ),
            child: const Text('Continue', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: _colorAnimation.value,
              borderRadius: BorderRadius.circular(12),
              border: widget.value
                  ? Border.all(
                      color: widget.iconColor.withOpacity(0.3),
                      width: 1,
                    )
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _handleToggle,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Privacy Icon
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: widget.enabled
                              ? (widget.value 
                                 ? widget.iconColor.withOpacity(0.15)
                                 : Colors.grey[100])
                              : Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: widget.value
                              ? Border.all(
                                  color: widget.iconColor.withOpacity(0.3),
                                  width: 1,
                                )
                              : null,
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Icon(
                                widget.icon,
                                color: widget.enabled
                                    ? (widget.value 
                                       ? widget.iconColor 
                                       : Colors.grey[500])
                                    : Colors.grey[400],
                                size: 22,
                              ),
                            ),
                            
                            // Privacy shield overlay when enabled
                            if (widget.value)
                              Positioned(
                                bottom: 2,
                                right: 2,
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: widget.iconColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.shield,
                                    color: Colors.white,
                                    size: 10,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(width: 16),
                      
                      // Title and Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    widget.title,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: widget.enabled 
                                          ? Colors.black87 
                                          : Colors.grey[400],
                                    ),
                                  ),
                                ),
                                
                                // Privacy status indicator
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: widget.value
                                        ? KeralaColors.primaryGreen.withOpacity(0.1)
                                        : KeralaColors.kathakaliRed.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    widget.value ? 'ON' : 'OFF',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: widget.value
                                          ? KeralaColors.primaryGreen
                                          : KeralaColors.kathakaliRed,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 4),
                            
                            Text(
                              widget.subtitle,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: widget.enabled 
                                    ? Colors.grey[600] 
                                    : Colors.grey[400],
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(width: 12),
                      
                      // Enhanced Toggle Switch
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 52,
                        height: 32,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: widget.enabled
                              ? (widget.value 
                                 ? widget.iconColor 
                                 : Colors.grey[300])
                              : Colors.grey[200],
                          boxShadow: widget.enabled && widget.value
                              ? [
                                  BoxShadow(
                                    color: widget.iconColor.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Stack(
                          children: [
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeInOut,
                              left: widget.value ? 22 : 2,
                              top: 2,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: widget.value
                                    ? Icon(
                                        Icons.check,
                                        size: 16,
                                        color: widget.iconColor,
                                      )
                                    : Icon(
                                        Icons.close,
                                        size: 16,
                                        color: Colors.grey[400],
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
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

/// Notification Toggle Tile for notifications settings
class NotificationToggleTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  const NotificationToggleTile({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: value ? iconColor.withOpacity(0.05) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: value
            ? Border.all(
                color: iconColor.withOpacity(0.2),
                width: 1,
              )
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? () => onChanged(!value) : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Notification Icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: enabled
                        ? (value 
                           ? iconColor.withOpacity(0.15)
                           : Colors.grey[100])
                        : Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Icon(
                          icon,
                          color: enabled
                              ? (value ? iconColor : Colors.grey[500])
                              : Colors.grey[400],
                          size: 22,
                        ),
                      ),
                      
                      // Notification badge when enabled
                      if (value)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: iconColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Title and Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: enabled ? Colors.black87 : Colors.grey[400],
                        ),
                      ),
                      
                      const SizedBox(height: 4),
                      
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: enabled ? Colors.grey[600] : Colors.grey[400],
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Toggle Switch
                Switch(
                  value: value,
                  onChanged: enabled ? onChanged : null,
                  activeColor: iconColor,
                  activeTrackColor: iconColor.withOpacity(0.3),
                  inactiveThumbColor: Colors.grey[400],
                  inactiveTrackColor: Colors.grey[300],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
