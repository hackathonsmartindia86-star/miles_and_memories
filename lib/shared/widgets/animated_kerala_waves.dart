import 'package:flutter/material.dart';
import 'kerala_wave_painter.dart';
import '../../core/theme/kerala_colors.dart';

class AnimatedKeralaWaves extends StatefulWidget {
  final double height;
  final Color color;
  final WaveType waveType;
  final Duration duration;
  final bool showGradient;

  const AnimatedKeralaWaves({
    Key? key,
    this.height = 100.0,
    this.color = KeralaColors.primaryGreen,
    this.waveType = WaveType.kerala,
    this.duration = const Duration(seconds: 3),
    this.showGradient = true,
  }) : super(key: key);

  @override
  State<AnimatedKeralaWaves> createState() => _AnimatedKeralaWavesState();
}

class _AnimatedKeralaWavesState extends State<AnimatedKeralaWaves>
    with SingleTickerProviderStateMixin {
  
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    
    _animation = Tween<double>(
      begin: 0.0,
      end: 2.0 * 3.14159, // 2π for full wave cycle
    ).animate(_controller);
    
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          painter: KeralaWavePainter(
            color: widget.color,
            waveHeight: widget.height * 0.3,
            offset: _animation.value,
            waveType: widget.waveType,
            showGradient: widget.showGradient,
          ),
          size: Size(double.infinity, widget.height),
        );
      },
    );
  }
}
