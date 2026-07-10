import 'dart:math';
import 'package:flutter/material.dart';
import 'package:stardust/core/theme/theme.dart';

class AnimatedStarBackground extends StatefulWidget {
  final Widget child;

  const AnimatedStarBackground({super.key, required this.child});

  @override
  State<AnimatedStarBackground> createState() => _AnimatedStarBackgroundState();
}

class _AnimatedStarBackgroundState extends State<AnimatedStarBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<Star> _stars = [];
  final Random _random = Random();
  static const int _starCount = 80;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    // Generate initial star collection
    for (int i = 0; i < _starCount; i++) {
      _stars.add(
        Star(
          x: _random.nextDouble(),
          y: _random.nextDouble(),
          size: _random.nextDouble() * 2.0 + 0.5,
          speed: _random.nextDouble() * 0.02 + 0.005,
          opacity: _random.nextDouble() * 0.7 + 0.3,
          twinkleSpeed: _random.nextDouble() * 3.0 + 1.0,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Dark space cosmic background gradient
        Container(
          decoration: const BoxDecoration(gradient: AppColors.cosmicGradient),
        ),
        // Animated stars overlay
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // Update positions incrementally
            for (var star in _stars) {
              star.y -= star.speed * 0.01;
              if (star.y < 0) {
                star.y = 1.0;
                star.x = _random.nextDouble();
              }
            }
            return CustomPaint(
              painter: StarfieldPainter(_stars, _controller.value),
              size: Size.infinite,
            );
          },
        ),
        // Child content
        widget.child,
      ],
    );
  }
}

class Star {
  double x;
  double y;
  final double size;
  final double speed;
  final double opacity;
  final double twinkleSpeed;

  Star({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.twinkleSpeed,
  });
}

class StarfieldPainter extends CustomPainter {
  final List<Star> stars;
  final double animationValue;

  StarfieldPainter(this.stars, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;

    for (var star in stars) {
      // Twinkle calculation using sine wave
      final twinkle = sin(animationValue * 2 * pi * star.twinkleSpeed);
      final currentOpacity = (star.opacity + (twinkle * 0.2)).clamp(0.1, 1.0);

      paint.color = Colors.white.withOpacity(currentOpacity);

      // Map normal coordinate space (0-1) to widget bounds
      final dx = star.x * size.width;
      final dy = star.y * size.height;

      // Add a subtle glowing halo for larger stars
      if (star.size > 1.8) {
        final glowPaint = Paint()
          ..color = AppColors.secondaryAccent.withOpacity(currentOpacity * 0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
        canvas.drawCircle(Offset(dx, dy), star.size * 2.5, glowPaint);
      }

      canvas.drawCircle(Offset(dx, dy), star.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
