import 'dart:math';
import 'package:flutter/material.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/utils/astronomy_utils.dart';
import 'package:stardust/features/sky_map/data/celestial_catalog.dart';

class SkyMapPainter extends CustomPainter {
  final List<CelestialObject> objects;
  final double zoom;
  final Offset panOffset;
  final CelestialObject? selectedObject;
  final bool showConstellations;
  final bool showGrid;

  SkyMapPainter({
    required this.objects,
    required this.zoom,
    required this.panOffset,
    required this.selectedObject,
    this.showConstellations = true,
    this.showGrid = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final canvasSize = Size2D(size.width, size.height);

    // Paints
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final axisPaint = Paint()
      ..color = AppColors.secondaryAccent.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final constellationPaint = Paint()
      ..color = AppColors.secondaryAccent.withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final labelStyle = const TextStyle(color: Colors.white38, fontSize: 9);

    // 1. Draw Grid Lines (Azimuth/Elevation Grid)
    if (showGrid) {
      final baseRadius = min(size.width, size.height) * 0.9 * zoom;

      // Horizontal Equatorial/Declination rings
      for (double rFactor in [0.25, 0.5, 0.75, 1.0]) {
        canvas.drawCircle(center + panOffset, baseRadius * rFactor, gridPaint);
      }

      // Axial cross rays
      canvas.drawLine(
        Offset(0, center.dy) + panOffset,
        Offset(size.width, center.dy) + panOffset,
        axisPaint,
      );
      canvas.drawLine(
        Offset(center.dx, 0) + panOffset,
        Offset(center.dx, size.height) + panOffset,
        axisPaint,
      );

      // Draw grid degree markers
      final textPainter = TextPainter(textDirection: TextDirection.ltr);
      for (int i = 0; i < 4; i++) {
        final angle = i * pi / 2 - pi / 2;
        final degreeLabel = ['N', 'E', 'S', 'W'][i];
        textPainter.text = TextSpan(
          text: degreeLabel,
          style: TextStyle(
            color: AppColors.highlight.withOpacity(0.5),
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
        );
        textPainter.layout();
        final offset =
            center +
            panOffset +
            Offset(cos(angle) * baseRadius, sin(angle) * baseRadius);
        textPainter.paint(
          canvas,
          offset - Offset(textPainter.width / 2, textPainter.height / 2),
        );
      }
    }

    // Map object coordinate projections
    final Map<String, Offset> projectedOffsets = {};

    for (var obj in objects) {
      final projection = AstronomyUtils.projectTo2D(
        obj.ra,
        obj.dec,
        zoom,
        panOffset.dx,
        panOffset.dy,
        canvasSize,
      );
      projectedOffsets[obj.id] = Offset(projection['x']!, projection['y']!);
    }

    // 2. Draw Constellation Connectors
    if (showConstellations) {
      for (var line in CelestialCatalog.constellationLines) {
        final start = projectedOffsets[line.starId1];
        final end = projectedOffsets[line.starId2];
        if (start != null && end != null) {
          canvas.drawLine(start, end, constellationPaint);
        }
      }
    }

    // 3. Draw Celestial Objects (Stars, Planets, Messiers)
    for (var obj in objects) {
      final offset = projectedOffsets[obj.id];
      if (offset == null) continue;

      // Skip drawing if outside canvas boundaries (optimization)
      if (offset.dx < -50 ||
          offset.dx > size.width + 50 ||
          offset.dy < -50 ||
          offset.dy > size.height + 50) {
        continue;
      }

      final isSelected = selectedObject?.id == obj.id;

      // Draw select glow
      if (isSelected) {
        final selectGlow = Paint()
          ..color = AppColors.highlight.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);
        canvas.drawCircle(offset, 14, selectGlow);

        final borderPaint = Paint()
          ..color = AppColors.highlight
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        canvas.drawCircle(offset, 12, borderPaint);
      }

      switch (obj.type) {
        case CelestialType.star:
          // Size maps reverse of magnitude (lower mag = brighter = larger radius)
          final radius = (3.5 - obj.magnitude).clamp(1.5, 6.0);
          final starPaint = Paint()..color = obj.color;

          // Draw glow for bright stars
          if (obj.magnitude < 1.0) {
            final starGlow = Paint()
              ..color = obj.color.withOpacity(0.3)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
            canvas.drawCircle(offset, radius * 2, starGlow);
          }
          canvas.drawCircle(offset, radius, starPaint);

          // Star label
          if (zoom > 1.2 || isSelected || obj.magnitude < 1.0) {
            _drawLabel(canvas, obj.commonName, offset, labelStyle);
          }
          break;

        case CelestialType.planet:
          final planetPaint = Paint()..color = obj.color;
          // Inner core
          canvas.drawCircle(offset, 5.0, planetPaint);

          // Orbit rings around planet icon
          final ringPaint = Paint()
            ..color = obj.color.withOpacity(0.4)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0;
          canvas.drawCircle(offset, 8.0, ringPaint);

          _drawLabel(
            canvas,
            obj.commonName,
            offset,
            TextStyle(
              color: obj.color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          );
          break;

        case CelestialType.messier:
          // Galaxy or Nebula dashed indicators
          final messierPaint = Paint()
            ..color = obj.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0;

          // Draw elliptical ring representing galaxy disk
          canvas.drawOval(
            Rect.fromCenter(center: offset, width: 14, height: 8),
            messierPaint,
          );

          // Draw center core
          canvas.drawCircle(offset, 2.0, Paint()..color = obj.color);

          _drawLabel(
            canvas,
            obj.commonName,
            offset,
            TextStyle(
              color: obj.color.withOpacity(0.8),
              fontSize: 9,
              fontStyle: FontStyle.italic,
            ),
          );
          break;
      }
    }
  }

  void _drawLabel(Canvas canvas, String text, Offset offset, TextStyle style) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();

    // Position label slightly below the celestial object circle
    canvas.save();
    canvas.translate(offset.dx - textPainter.width / 2, offset.dy + 12);
    textPainter.paint(canvas, Offset.zero);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SkyMapPainter oldDelegate) {
    return oldDelegate.zoom != zoom ||
        oldDelegate.panOffset != panOffset ||
        oldDelegate.selectedObject != selectedObject ||
        oldDelegate.showConstellations != showConstellations ||
        oldDelegate.showGrid != showGrid;
  }
}
