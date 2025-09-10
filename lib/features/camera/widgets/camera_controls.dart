import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'dart:math' as math;
import '../../../core/theme/kerala_colors.dart';

class CameraControls extends StatefulWidget {
  final CameraController controller;
  final VoidCallback onTakePicture;
  final VoidCallback onSwitchCamera;
  final VoidCallback? onClose;
  final bool isRecording;
  final VoidCallback? onToggleRecording;
  final Function(Offset)? onFocusTap;

  const CameraControls({
    Key? key,
    required this.controller,
    required this.onTakePicture,
    required this.onSwitchCamera,
    this.onClose,
    this.isRecording = false,
    this.onToggleRecording,
    this.onFocusTap,
  }) : super(key: key);

  @override
  State<CameraControls> createState() => _CameraControlsState();
}

class _CameraControlsState extends State<CameraControls>
    with TickerProviderStateMixin {
  
  late AnimationController _captureAnimationController;
  late AnimationController _pulseAnimationController;
  late AnimationController _focusAnimationController;
  
  late Animation<double> _captureScaleAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _focusScaleAnimation;
  late Animation<double> _focusOpacityAnimation;
  
  FlashMode _currentFlashMode = FlashMode.auto;
  double _currentZoom = 1.0;
  double _minZoom = 1.0;
  double _maxZoom = 8.0;
  bool _isZoomVisible = false;
  
  Offset? _focusPoint;
  bool _showFocusIndicator = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeCameraSettings();
  }

  void _initializeAnimations() {
    _captureAnimationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    _pulseAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _focusAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _captureScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.8,
    ).animate(CurvedAnimation(
      parent: _captureAnimationController,
      curve: Curves.easeInOut,
    ));
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseAnimationController,
      curve: Curves.easeInOut,
    ));
    
    _focusScaleAnimation = Tween<double>(
      begin: 1.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _focusAnimationController,
      curve: Curves.easeOut,
    ));
    
    _focusOpacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _focusAnimationController,
      curve: Curves.easeOut,
    ));
    
    if (widget.isRecording) {
      _pulseAnimationController.repeat(reverse: true);
    }
  }

  void _initializeCameraSettings() {
    if (widget.controller.value.isInitialized) {
      _currentFlashMode = widget.controller.value.flashMode;
      _getZoomLimits();
    }
  }

  Future<void> _getZoomLimits() async {
    try {
      _minZoom = await widget.controller.getMinZoomLevel();
      _maxZoom = await widget.controller.getMaxZoomLevel();
      setState(() {});
    } catch (e) {
      // Handle error
    }
  }

  @override
  void didUpdateWidget(CameraControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.isRecording && !oldWidget.isRecording) {
      _pulseAnimationController.repeat(reverse: true);
    } else if (!widget.isRecording && oldWidget.isRecording) {
      _pulseAnimationController.stop();
      _pulseAnimationController.reset();
    }
  }

  @override
  void dispose() {
    _captureAnimationController.dispose();
    _pulseAnimationController.dispose();
    _focusAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Focus indicator
        if (_showFocusIndicator && _focusPoint != null)
          Positioned(
            left: _focusPoint!.dx - 30,
            top: _focusPoint!.dy - 30,
            child: _buildFocusIndicator(),
          ),
        
        // Top controls
        _buildTopControls(),
        
        // Bottom controls
        _buildBottomControls(),
        
        // Side zoom control
        if (_isZoomVisible) _buildZoomControl(),
      ],
    );
  }

  Widget _buildTopControls() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 16,
      right: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Close button
          if (widget.onClose != null)
            _buildControlButton(
              icon: Icons.close,
              onTap: widget.onClose!,
            ),
          
          const Spacer(),
          
          // Flash button
          _buildControlButton(
            icon: _getFlashIcon(),
            onTap: _toggleFlashMode,
            isActive: _currentFlashMode != FlashMode.off,
          ),
          
          const SizedBox(width: 12),
          
          // Settings button
          _buildControlButton(
            icon: Icons.settings,
            onTap: _showCameraSettings,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      bottom: MediaQuery.of(context).padding.bottom + 24,
      left: 0,
      right: 0,
      child: Column(
        children: [
          // Zoom indicator
          if (_isZoomVisible)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${_currentZoom.toStringAsFixed(1)}x',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          
          // Main controls row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Gallery/Preview button
                _buildGalleryButton(),
                
                // Capture button
                _buildCaptureButton(),
                
                // Switch camera button
                _buildControlButton(
                  icon: Icons.flip_camera_ios,
                  onTap: widget.onSwitchCamera,
                  size: 56,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaptureButton() {
    return GestureDetector(
      onTap: _handleCapture,
      onTapDown: (_) => _captureAnimationController.forward(),
      onTapUp: (_) => _captureAnimationController.reverse(),
      onTapCancel: () => _captureAnimationController.reverse(),
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _captureAnimationController,
          _pulseAnimationController,
        ]),
        builder: (context, child) {
          double scale = _captureScaleAnimation.value;
          if (widget.isRecording) {
            scale *= _pulseAnimation.value;
          }
          
          return Transform.scale(
            scale: scale,
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color: widget.isRecording 
                      ? KeralaColors.kathakaliRed 
                      : Colors.white,
                  width: 4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: widget.isRecording ? 32 : 68,
                  height: widget.isRecording ? 32 : 68,
                  decoration: BoxDecoration(
                    color: widget.isRecording 
                        ? KeralaColors.kathakaliRed 
                        : KeralaColors.primaryGreen,
                    shape: widget.isRecording 
                        ? BoxShape.rectangle 
                        : BoxShape.circle,
                    borderRadius: widget.isRecording 
                        ? BorderRadius.circular(6) 
                        : null,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
    bool isActive = false,
    double size = 48,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isActive 
              ? KeralaColors.primaryGreen.withOpacity(0.9)
              : Colors.black54,
          shape: BoxShape.circle,
          border: isActive 
              ? Border.all(color: Colors.white, width: 2)
              : null,
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: size * 0.5,
        ),
      ),
    );
  }

  Widget _buildGalleryButton() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black26, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          color: Colors.grey[200],
          child: const Icon(
            Icons.photo,
            color: Colors.grey,
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildZoomControl() {
    return Positioned(
      right: 16,
      top: MediaQuery.of(context).size.height * 0.3,
      bottom: MediaQuery.of(context).size.height * 0.3,
      child: Container(
        width: 40,
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            // Zoom in
            Expanded(
              child: GestureDetector(
                onTap: _zoomIn,
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
            
            // Zoom level indicator
            Container(
              width: 2,
              height: 60,
              color: Colors.white24,
              child: Stack(
                children: [
                  Positioned(
                    bottom: (_currentZoom - _minZoom) / (_maxZoom - _minZoom) * 56,
                    left: -2,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Zoom out
            Expanded(
              child: GestureDetector(
                onTap: _zoomOut,
                child: const Icon(
                  Icons.remove,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFocusIndicator() {
    return AnimatedBuilder(
      animation: _focusAnimationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _focusScaleAnimation.value,
          child: Opacity(
            opacity: _focusOpacityAnimation.value,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                border: Border.all(
                  color: KeralaColors.primaryGreen,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(
                Icons.center_focus_strong,
                color: KeralaColors.primaryGreen,
                size: 24,
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _getFlashIcon() {
    switch (_currentFlashMode) {
      case FlashMode.off:
        return Icons.flash_off;
      case FlashMode.auto:
        return Icons.flash_auto;
      case FlashMode.always:
        return Icons.flash_on;
      case FlashMode.torch:
        return Icons.highlight;
      default:
        return Icons.flash_auto;
    }
  }

  Future<void> _toggleFlashMode() async {
    FlashMode nextMode;
    switch (_currentFlashMode) {
      case FlashMode.off:
        nextMode = FlashMode.auto;
        break;
      case FlashMode.auto:
        nextMode = FlashMode.always;
        break;
      case FlashMode.always:
        nextMode = FlashMode.torch;
        break;
      case FlashMode.torch:
        nextMode = FlashMode.off;
        break;
      default:
        nextMode = FlashMode.auto;
        break;
    }

    try {
      await widget.controller.setFlashMode(nextMode);
      setState(() {
        _currentFlashMode = nextMode;
      });
      
      HapticFeedback.selectionClick();
    } catch (e) {
      // Handle error
    }
  }

  void _handleCapture() {
    HapticFeedback.heavyImpact();
    
    if (widget.onToggleRecording != null) {
      widget.onToggleRecording!();
    } else {
      widget.onTakePicture();
    }
  }

  void _zoomIn() {
    setState(() {
      _currentZoom = math.min(_currentZoom + 0.5, _maxZoom);
      _isZoomVisible = true;
    });
    _setZoom();
    _hideZoomAfterDelay();
  }

  void _zoomOut() {
    setState(() {
      _currentZoom = math.max(_currentZoom - 0.5, _minZoom);
      _isZoomVisible = true;
    });
    _setZoom();
    _hideZoomAfterDelay();
  }

  Future<void> _setZoom() async {
    try {
      await widget.controller.setZoomLevel(_currentZoom);
    } catch (e) {
      // Handle error
    }
  }

  void _hideZoomAfterDelay() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isZoomVisible = false;
        });
      }
    });
  }

  void _showCameraSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildSettingsBottomSheet(),
    );
  }

  Widget _buildSettingsBottomSheet() {
    return Container(
      height: 300,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Title
          Text(
            'Camera Settings',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: KeralaColors.teakBrown,
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Settings options
          Expanded(
            child: ListView(
              children: [
                _buildSettingTile(
                  title: 'Flash Mode',
                  subtitle: _getFlashModeText(),
                  icon: _getFlashIcon(),
                  onTap: _toggleFlashMode,
                ),
                
                _buildSettingTile(
                  title: 'Grid Lines',
                  subtitle: 'Show composition grid',
                  icon: Icons.grid_on,
                  onTap: () {},
                ),
                
                _buildSettingTile(
                  title: 'Timer',
                  subtitle: 'Set capture timer',
                  icon: Icons.timer,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: KeralaColors.primaryGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: KeralaColors.primaryGreen,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  String _getFlashModeText() {
    switch (_currentFlashMode) {
      case FlashMode.off:
        return 'Off';
      case FlashMode.auto:
        return 'Auto';
      case FlashMode.always:
        return 'On';
      case FlashMode.torch:
        return 'Torch';
      default:
        return 'Auto';
    }
  }

  void _handleFocusTap(Offset globalPosition) {
    if (widget.onFocusTap != null) {
      widget.onFocusTap!(globalPosition);
    }
    
    setState(() {
      _focusPoint = globalPosition;
      _showFocusIndicator = true;
    });
    
    _focusAnimationController.forward().then((_) {
      _focusAnimationController.reverse().then((_) {
        if (mounted) {
          setState(() {
            _showFocusIndicator = false;
          });
        }
      });
    });
  }
}
