import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../core/theme/kerala_colors.dart';

class KeralaWavePainter extends CustomPainter {
  final Color color;
  final double waveHeight;
  final double waveLength;
  final double offset;
  final WaveType waveType;
  final bool showGradient;

  KeralaWavePainter({
    this.color = const Color(0xFF4CAF50), // Fallback if KeralaColors not available
    this.waveHeight = 20.0,
    this.waveLength = 1.0,
    this.offset = 0.0,
    this.waveType = WaveType.sine,
    this.showGradient = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Create gradient if enabled
    if (showGradient) {
      paint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withOpacity(0.8),
          color.withOpacity(0.3),
          color.withOpacity(0.1),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    } else {
      paint.color = color;
    }

    final path = Path();
    
    switch (waveType) {
      case WaveType.sine:
        _drawSineWave(path, size);
        break;
      case WaveType.cosine:
        _drawCosineWave(path, size);
        break;
      case WaveType.backwater:
        _drawBackwaterWave(path, size);
        break;
      case WaveType.ocean:
        _drawOceanWave(path, size);
        break;
      case WaveType.kerala:
        _drawKeralaWave(path, size);
        break;
    }

    canvas.drawPath(path, paint);
  }

  void _drawSineWave(Path path, Size size) {
    path.moveTo(0, size.height);
    
    for (double x = 0; x <= size.width; x++) {
      final y = math.sin((x / size.width * waveLength * 2 * math.pi) + offset) 
          * waveHeight + (size.height - waveHeight);
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
  }

  void _drawCosineWave(Path path, Size size) {
    path.moveTo(0, size.height);
    
    for (double x = 0; x <= size.width; x++) {
      final y = math.cos((x / size.width * waveLength * 2 * math.pi) + offset) 
          * waveHeight + (size.height - waveHeight);
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
  }

  void _drawBackwaterWave(Path path, Size size) {
    path.moveTo(0, size.height);
    
    // Create gentle backwater-like waves
    for (double x = 0; x <= size.width; x++) {
      final wave1 = math.sin((x / size.width * 2 * math.pi) + offset) * waveHeight * 0.6;
      final wave2 = math.sin((x / size.width * 4 * math.pi) + offset * 1.5) * waveHeight * 0.3;
      final wave3 = math.sin((x / size.width * 6 * math.pi) + offset * 2) * waveHeight * 0.1;
      
      final y = wave1 + wave2 + wave3 + (size.height - waveHeight);
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
  }

  void _drawOceanWave(Path path, Size size) {
    path.moveTo(0, size.height);
    
    // Create more dynamic ocean-like waves
    for (double x = 0; x <= size.width; x++) {
      final wave1 = math.sin((x / size.width * 1.5 * math.pi) + offset) * waveHeight;
      final wave2 = math.sin((x / size.width * 3 * math.pi) + offset * 2) * waveHeight * 0.5;
      final wave3 = math.cos((x / size.width * 5 * math.pi) + offset * 3) * waveHeight * 0.2;
      
      final y = wave1 + wave2 + wave3 + (size.height - waveHeight * 1.5);
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
  }

  void _drawKeralaWave(Path path, Size size) {
    path.moveTo(0, size.height);
    
    // Create Kerala-inspired flowing waves (like coconut fronds)
    final segments = size.width / 40;
    
    for (double x = 0; x <= size.width; x += segments) {
      final normalizedX = x / size.width;
      
      // Main wave with Kerala-style curves
      final wave1 = math.sin((normalizedX * 3 * math.pi) + offset) * waveHeight;
      final wave2 = math.sin((normalizedX * 6 * math.pi) + offset * 1.3) * waveHeight * 0.4;
      final wave3 = math.cos((normalizedX * 9 * math.pi) + offset * 1.7) * waveHeight * 0.2;
      
      // Add some randomness for natural feel
      final randomFactor = math.sin(normalizedX * 12 + offset) * waveHeight * 0.1;
      
      final y = wave1 + wave2 + wave3 + randomFactor + (size.height - waveHeight);
      
      if (x == 0) {
        path.lineTo(x, y);
      } else {
        // Use quadratic curves for smoother Kerala-style waves
        final controlX = x - segments / 2;
        final controlY = y + waveHeight * 0.2;
        
        path.quadraticBezierTo(controlX, controlY, x, y);
      }
    }
    
    path.lineTo(size.width, size.height);
    path.close();
  }

  @override
  bool shouldRepaint(covariant KeralaWavePainter oldDelegate) {
    return oldDelegate.offset != offset ||
        oldDelegate.color != color ||
        oldDelegate.waveHeight != waveHeight ||
        oldDelegate.waveLength != waveLength ||
        oldDelegate.waveType != waveType ||
        oldDelegate.showGradient != showGradient;
  }
}

enum WaveType {
  sine,
  cosine,
  backwater,
  ocean,
  kerala,
}

// AnimatedKeralaWaves widget to use the painter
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
            color: widget.color,
            waveHeight: widget.amplitude,
            waveLength: widget.frequency,
            offset: _animation.value,
            waveType: widget.waveType,
            showGradient: true,
          ),
        );
      },
    );
  }
}
