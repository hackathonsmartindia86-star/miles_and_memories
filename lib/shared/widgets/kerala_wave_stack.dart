import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../core/theme/kerala_colors.dart';

class AnimatedKeralaWaves extends StatefulWidget {
  final double height;
  final Color color;
  final WaveType waveType;
  final Duration duration;
  final double amplitude;
  final double frequency;

  const AnimatedKeralaWaves({
    Key? key,
    required this.height,
    required this.color,
    this.waveType = WaveType.kerala,
    this.duration = const Duration(seconds: 3),
    this.amplitude = 20.0,
    this.frequency = 1.0,
  }) : super(key: key);

  @override
  State<AnimatedKeralaWaves> createState() => _AnimatedKeralaWavesState();
}

class _AnimatedKeralaWavesState extends State<AnimatedKeralaWaves>
    with SingleTickerProviderStateMixin {
  
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    
    _animation = Tween<double>(
      begin: 0.0,
      end: 2 * math.pi,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _animationController.repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          size: Size(double.infinity, widget.height),
          painter: KeralaWavePainter(
            animationValue: _animation.value,
            color: widget.color,
            waveType: widget.waveType,
            amplitude: widget.amplitude,
            frequency: widget.frequency,
          ),
        );
      },
    );
  }
}

class KeralaWavePainter extends CustomPainter {
  final double animationValue;
  final Color color;
  final WaveType waveType;
  final double amplitude;
  final double frequency;

  KeralaWavePainter({
    required this.animationValue,
    required this.color,
    required this.waveType,
    required this.amplitude,
    required this.frequency,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    
    switch (waveType) {
      case WaveType.kerala:
        _drawKeralaWave(canvas, size, paint, path);
        break;
      case WaveType.backwater:
        _drawBackwaterWave(canvas, size, paint, path);
        break;
      case WaveType.monsoon:
        _drawMonsoonWave(canvas, size, paint, path);
        break;
      case WaveType.gentle:
        _drawGentleWave(canvas, size, paint, path);
        break;
    }
  }

  void _drawKeralaWave(Canvas canvas, Size size, Paint paint, Path path) {
    path.moveTo(0, size.height);
    
    for (double x = 0; x <= size.width; x += 2) {
      final normalizedX = x / size.width;
      final waveHeight = amplitude * math.sin(
        (normalizedX * 4 * math.pi * frequency) + animationValue
      );
      
      // Add Kerala-specific wave pattern
      final secondaryWave = amplitude * 0.3 * math.sin(
        (normalizedX * 8 * math.pi * frequency) + (animationValue * 1.5)
      );
      
      final y = size.height * 0.8 + waveHeight + secondaryWave;
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
    
    canvas.drawPath(path, paint);
  }

  void _drawBackwaterWave(Canvas canvas, Size size, Paint paint, Path path) {
    path.moveTo(0, size.height);
    
    for (double x = 0; x <= size.width; x += 1) {
      final normalizedX = x / size.width;
      final waveHeight = amplitude * 0.5 * math.sin(
        (normalizedX * 2 * math.pi * frequency) + animationValue
      );
      
      final y = size.height * 0.9 + waveHeight;
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
    
    canvas.drawPath(path, paint);
  }

  void _drawMonsoonWave(Canvas canvas, Size size, Paint paint, Path path) {
    path.moveTo(0, size.height);
    
    for (double x = 0; x <= size.width; x += 1.5) {
      final normalizedX = x / size.width;
      final waveHeight = amplitude * math.sin(
        (normalizedX * 6 * math.pi * frequency) + animationValue
      );
      
      // Add turbulent effect for monsoon
      final turbulence = amplitude * 0.2 * math.sin(
        (normalizedX * 12 * math.pi * frequency) + (animationValue * 2)
      );
      
      final y = size.height * 0.7 + waveHeight + turbulence;
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
    
    canvas.drawPath(path, paint);
  }

  void _drawGentleWave(Canvas canvas, Size size, Paint paint, Path path) {
    path.moveTo(0, size.height);
    
    for (double x = 0; x <= size.width; x += 3) {
      final normalizedX = x / size.width;
      final waveHeight = amplitude * 0.7 * math.sin(
        (normalizedX * 3 * math.pi * frequency) + animationValue
      );
      
      final y = size.height * 0.85 + waveHeight;
      
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

enum WaveType {
  kerala,
  backwater,
  monsoon,
  gentle,
}

/// Multiple Kerala waves for layered effect
class LayeredKeralaWaves extends StatelessWidget {
  final double height;
  final List<Color> colors;
  final List<WaveType> waveTypes;
  final List<Duration> durations;

  const LayeredKeralaWaves({
    Key? key,
    required this.height,
    required this.colors,
    required this.waveTypes,
    required this.durations,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        children: List.generate(colors.length, (index) {
          return Positioned(
            bottom: index * 10.0,
            left: 0,
            right: 0,
            child: AnimatedKeralaWaves(
              height: height - (index * 20.0),
              color: colors[index],
              waveType: waveTypes.length > index 
                  ? waveTypes[index] 
                  : WaveType.kerala,
              duration: durations.length > index 
                  ? durations[index] 
                  : Duration(seconds: 3 + index),
              amplitude: 15.0 - (index * 3.0),
            ),
          );
        }),
      ),
    );
  }
}

/// Kerala wave with gradient effect
class GradientKeralaWaves extends StatefulWidget {
  final double height;
  final List<Color> gradientColors;
  final WaveType waveType;
  final Duration duration;

  const GradientKeralaWaves({
    Key? key,
    required this.height,
    required this.gradientColors,
    this.waveType = WaveType.kerala,
    this.duration = const Duration(seconds: 4),
  }) : super(key: key);

  @override
  State<GradientKeralaWaves> createState() => _GradientKeralaWavesState();
}

class _GradientKeralaWavesState extends State<GradientKeralaWaves>
    with SingleTickerProviderStateMixin {
  
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    
    _animationController.repeat();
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
        return CustomPaint(
          size: Size(double.infinity, widget.height),
          painter: GradientWavePainter(
            animationValue: _animationController.value * 2 * math.pi,
            gradientColors: widget.gradientColors,
            waveType: widget.waveType,
          ),
        );
      },
    );
  }
}

class GradientWavePainter extends CustomPainter {
  final double animationValue;
  final List<Color> gradientColors;
  final WaveType waveType;

  GradientWavePainter({
    required this.animationValue,
    required this.gradientColors,
    required this.waveType,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: gradientColors,
    );
    
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height);
    
    for (double x = 0; x <= size.width; x += 2) {
      final normalizedX = x / size.width;
      final waveHeight = 20 * math.sin(
        (normalizedX * 4 * math.pi) + animationValue
      );
      
      final y = size.height * 0.8 + waveHeight;
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Preset Kerala wave configurations
class KeralaWavePresets {
  static Widget authenticKeralaWaves({required double height}) {
    return LayeredKeralaWaves(
      height: height,
      colors: [
        KeralaColors.primaryGreen.withOpacity(0.3),
        KeralaColors.coconutGreen.withOpacity(0.5),
        KeralaColors.primaryGreen.withOpacity(0.7),
      ],
      waveTypes: [WaveType.gentle, WaveType.kerala, WaveType.backwater],
      durations: [
        const Duration(seconds: 4),
        const Duration(seconds: 3),
        const Duration(seconds: 5),
      ],
    );
  }

  static Widget monsoonWaves({required double height}) {
    return GradientKeralaWaves(
      height: height,
      gradientColors: [
        KeralaColors.monsoonBlue.withOpacity(0.3),
        KeralaColors.backwaterBlue.withOpacity(0.6),
        KeralaColors.monsoonBlue.withOpacity(0.8),
      ],
      waveType: WaveType.monsoon,
      duration: const Duration(seconds: 2),
    );
  }

  static Widget backwaterWaves({required double height}) {
    return AnimatedKeralaWaves(
      height: height,
      color: KeralaColors.backwaterBlue.withOpacity(0.4),
      waveType: WaveType.backwater,
      duration: const Duration(seconds: 6),
      amplitude: 12.0,
    );
  }
}
