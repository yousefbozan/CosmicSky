import 'package:flutter/material.dart';
import 'package:stardust/core/theme/theme.dart';

class ArTargetReticle extends StatelessWidget {
  final bool locked;

  const ArTargetReticle({super.key, required this.locked});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: locked ? 62 : 72,
          height: locked ? 62 : 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: locked ? AppColors.success : AppColors.secondaryAccent,
              width: locked ? 2 : 1.2,
            ),
            boxShadow: locked
                ? glowShadow(
                    color: AppColors.success,
                    radius: 18,
                    opacity: 0.25,
                  )
                : null,
          ),
          child: CustomPaint(painter: _ReticlePainter(locked: locked)),
        ),
      ),
    );
  }
}

class _ReticlePainter extends CustomPainter {
  final bool locked;

  const _ReticlePainter({required this.locked});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = (locked ? AppColors.success : AppColors.secondaryAccent)
          .withOpacity(0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawLine(Offset(0, center.dy), Offset(14, center.dy), paint);
    canvas.drawLine(
      Offset(size.width - 14, center.dy),
      Offset(size.width, center.dy),
      paint,
    );
    canvas.drawLine(Offset(center.dx, 0), Offset(center.dx, 14), paint);
    canvas.drawLine(
      Offset(center.dx, size.height - 14),
      Offset(center.dx, size.height),
      paint,
    );
    if (locked) {
      paint.style = PaintingStyle.fill;
      canvas.drawCircle(center, 4, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ReticlePainter oldDelegate) {
    return oldDelegate.locked != locked;
  }
}
