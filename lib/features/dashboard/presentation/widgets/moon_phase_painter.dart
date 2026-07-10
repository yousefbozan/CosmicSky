import 'dart:math';
import 'package:flutter/material.dart';
import 'package:stardust/core/theme/theme.dart';

class MoonPhaseWidget extends StatelessWidget {
  final double phase; // 0.0 to 1.0
  final double size;

  const MoonPhaseWidget({super.key, required this.phase, this.size = 80.0});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: MoonPhasePainter(phase: phase)),
    );
  }
}

class MoonPhasePainter extends CustomPainter {
  final double phase; // 0.0 to 1.0

  MoonPhasePainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 * 0.9;

    // Paints
    final darkPaint = Paint()
      ..color = const Color(0xFF1E2030)
      ..style = PaintingStyle.fill;

    final litPaint = Paint()
      ..color = AppColors.highlight
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.solid,
        0.5,
      ); // Stellar glow

    // Draw background (dark moon circle)
    canvas.drawCircle(center, radius, darkPaint);

    final Path litPath = Path();

    // Map phase to angle calculations
    // 0.0 = New Moon (Fully dark)
    // 0.25 = First Quarter (Right half lit)
    // 0.5 = Full Moon (Fully lit)
    // 0.75 = Third Quarter (Left half lit)
    // 1.0 = New Moon

    if (phase >= 0.0 && phase <= 0.5) {
      // Waxing phases: Right side is illuminated
      final double percentLit = phase * 2.0; // 0.0 (New) to 1.0 (Full)

      litPath.addArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2, // Start at 12 o'clock
        pi, // Draw semi-circle to 6 o'clock (right side)
      );

      if (percentLit < 0.5) {
        // Crescent: Inner shadow curves to the right
        // We draw the shadow arc sweeping back to the center line
        final widthFactor = (1.0 - (percentLit * 2.0)); // 1.0 down to 0.0
        final shadowRect = Rect.fromCenter(
          center: center,
          width: radius * 2 * widthFactor,
          height: radius * 2,
        );
        final shadowPath = Path()..addArc(shadowRect, -pi / 2, pi);

        final finalPath = Path.combine(
          PathOperation.difference,
          litPath,
          shadowPath,
        );
        canvas.drawPath(finalPath, litPaint);
      } else {
        // Gibbous: Lit area bulges to the left
        final widthFactor = ((percentLit - 0.5) * 2.0); // 0.0 up to 1.0
        final bulgeRect = Rect.fromCenter(
          center: center,
          width: radius * 2 * widthFactor,
          height: radius * 2,
        );
        final bulgePath = Path()..addArc(bulgeRect, pi / 2, pi);

        final finalPath = Path.combine(PathOperation.union, litPath, bulgePath);
        canvas.drawPath(finalPath, litPaint);
      }
    } else {
      // Waning phases: Left side is illuminated
      final double percentLit =
          (1.0 - phase) * 2.0; // 1.0 (Full) down to 0.0 (New)

      litPath.addArc(
        Rect.fromCircle(center: center, radius: radius),
        pi / 2, // Start at 6 o'clock
        pi, // Draw semi-circle to 12 o'clock (left side)
      );

      if (percentLit < 0.5) {
        // Crescent: Inner shadow curves to the left
        final widthFactor = (1.0 - (percentLit * 2.0)); // 1.0 down to 0.0
        final shadowRect = Rect.fromCenter(
          center: center,
          width: radius * 2 * widthFactor,
          height: radius * 2,
        );
        final shadowPath = Path()..addArc(shadowRect, pi / 2, pi);

        final finalPath = Path.combine(
          PathOperation.difference,
          litPath,
          shadowPath,
        );
        canvas.drawPath(finalPath, litPaint);
      } else {
        // Gibbous: Lit area bulges to the right
        final widthFactor = ((percentLit - 0.5) * 2.0); // 0.0 up to 1.0
        final bulgeRect = Rect.fromCenter(
          center: center,
          width: radius * 2 * widthFactor,
          height: radius * 2,
        );
        final bulgePath = Path()..addArc(bulgeRect, -pi / 2, pi);

        final finalPath = Path.combine(PathOperation.union, litPath, bulgePath);
        canvas.drawPath(finalPath, litPaint);
      }
    }

    // Draw lunar details (craters texture) overlay with soft blending
    final detailPaint = Paint()
      ..color = Colors.black.withOpacity(0.08)
      ..style = PaintingStyle.fill;

    // Draw some random ellipses representing lunar maria
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - radius * 0.3, center.dy - radius * 0.2),
        width: radius * 0.4,
        height: radius * 0.3,
      ),
      detailPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + radius * 0.2, center.dy - radius * 0.4),
        width: radius * 0.3,
        height: radius * 0.2,
      ),
      detailPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - radius * 0.1, center.dy + radius * 0.3),
        width: radius * 0.5,
        height: radius * 0.3,
      ),
      detailPaint,
    );
  }

  @override
  bool shouldRepaint(covariant MoonPhasePainter oldDelegate) =>
      oldDelegate.phase != phase;
}
