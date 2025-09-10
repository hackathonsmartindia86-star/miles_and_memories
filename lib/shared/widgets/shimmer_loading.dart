import 'package:flutter/material.dart';
import '../../core/theme/kerala_colors.dart';
import 'dart:math' as math;

class ShimmerLoading extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Color? baseColor;
  final Color? highlightColor;
  final Duration duration;

  const ShimmerLoading({
    Key? key,
    required this.width,
    required this.height,
    this.borderRadius = 8.0,
    this.margin,
    this.padding,
    this.baseColor,
    this.highlightColor,
    this.duration = const Duration(milliseconds: 1500),
  }) : super(key: key);

  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading>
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
      begin: -1.0,
      end: 1.0,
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
    final baseColor = widget.baseColor ?? Colors.grey[300]!;
    final highlightColor = widget.highlightColor ?? Colors.grey[100]!;
    
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          margin: widget.margin,
          padding: widget.padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [
                0.0,
                0.5,
                1.0,
              ],
              colors: [
                baseColor,
                highlightColor,
                baseColor,
              ],
              transform: GradientRotation(_animation.value * 0.5),
            ),
          ),
        );
      },
    );
  }
}

/// Kerala-themed shimmer loading with wave pattern
class KeralaShimmerLoading extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  const KeralaShimmerLoading({
    Key? key,
    required this.width,
    required this.height,
    this.borderRadius = 12.0,
    this.margin,
  }) : super(key: key);

  @override
  State<KeralaShimmerLoading> createState() => _KeralaShimmerLoadingState();
}

class _KeralaShimmerLoadingState extends State<KeralaShimmerLoading>
    with SingleTickerProviderStateMixin {
  
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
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
        return Container(
          width: widget.width,
          height: widget.height,
          margin: widget.margin,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                KeralaColors.primaryGreen.withOpacity(0.1),
                KeralaColors.coconutGreen.withOpacity(0.2),
                KeralaColors.primaryGreen.withOpacity(0.1),
              ],
              stops: [
                0.0,
                _animation.value,
                1.0,
              ],
            ),
          ),
          child: CustomPaint(
            painter: WaveShimmerPainter(
              animationValue: _animation.value,
              color: Colors.white.withOpacity(0.3),
            ),
          ),
        );
      },
    );
  }
}

class WaveShimmerPainter extends CustomPainter {
  final double animationValue;
  final Color color;

  WaveShimmerPainter({
    required this.animationValue,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final waveHeight = 8.0;
    final waveLength = size.width / 3;
    final offset = animationValue * waveLength;

    path.moveTo(-waveLength + offset, size.height / 2);

    for (double x = -waveLength + offset; x <= size.width + waveLength; x += waveLength / 10) {
      final y = size.height / 2 + 
          waveHeight * math.sin((x / waveLength) * 2 * math.pi);
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.clipRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(12),
    ));
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Specialized shimmer widgets for common use cases
class PostShimmer extends StatelessWidget {
  const PostShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post header
          Row(
            children: [
              const ShimmerLoading(width: 40, height: 40, borderRadius: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ShimmerLoading(width: 120, height: 16, borderRadius: 8),
                    const SizedBox(height: 4),
                    const ShimmerLoading(width: 80, height: 12, borderRadius: 6),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Post image
          const ShimmerLoading(
            width: double.infinity,
            height: 200,
            borderRadius: 12,
          ),
          
          const SizedBox(height: 12),
          
          // Post content
          const ShimmerLoading(width: double.infinity, height: 16, borderRadius: 8),
          const SizedBox(height: 6),
          const ShimmerLoading(width: 250, height: 16, borderRadius: 8),
          const SizedBox(height: 6),
          const ShimmerLoading(width: 180, height: 16, borderRadius: 8),
        ],
      ),
    );
  }
}

class LocationCardShimmer extends StatelessWidget {
  const LocationCardShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const KeralaShimmerLoading(
            width: double.infinity,
            height: 160,
            borderRadius: 12,
          ),
          
          const SizedBox(height: 8),
          
          const ShimmerLoading(width: 140, height: 18, borderRadius: 9),
          const SizedBox(height: 4),
          const ShimmerLoading(width: 100, height: 14, borderRadius: 7),
        ],
      ),
    );
  }
}

/// Import required for math functions

