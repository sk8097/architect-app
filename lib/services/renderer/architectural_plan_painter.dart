import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../models/plan_models/plan_model.dart';

/// Professional architectural floor plan renderer
/// Based on Architect Engine's Python renderer but optimized for Flutter Canvas
class ArchitecturalPlanPainter extends CustomPainter {
  final PlanModel plan;
  final double scale;

  ArchitecturalPlanPainter({required this.plan, required this.scale});

  @override
  void paint(Canvas canvas, Size size) {
    final W = plan.plot.width;
    final D = plan.plot.depth;

    // Calculate scale to fit in available size
    final availableWidth = size.width * 0.8;
    final availableHeight = size.height * 0.6;
    final scaleX = availableWidth / W;
    final scaleY = availableHeight / D;
    final fitScale = scaleX < scaleY ? scaleX : scaleY;

    final pad = 100.0;
    final header = 150.0;
    final footer = 100.0;

    final ox = (size.width - W * fitScale) / 2;
    final oy = header;

    // Helper functions for coordinate transformation
    double sx(double x) => ox + (x * fitScale);
    double sy(double y) => oy + (D - y) * fitScale;

    // Colors
    final bgColor = _parseColor(plan.render.backgroundColor);
    final wallColor = _parseColor(plan.render.wallColor);
    final furnColor = _parseColor(plan.render.furnitureColor);
    final accentColor = _parseColor(plan.render.accentColor);

    // Background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = bgColor,
    );

    // Title
    _drawText(
      canvas,
      '${plan.project.plotLabel} — ${plan.project.bhk}BHK',
      Offset(size.width / 2, 40),
      fontSize: 32,
      color: const Color(0xFF111827),
      bold: true,
      center: true,
    );

    // Subtitle
    _drawText(
      canvas,
      '${plan.project.facing} FACING • CONCEPT DRAFT',
      Offset(size.width / 2, 80),
      fontSize: 16,
      color: const Color(0xFF374151),
      center: true,
    );

    // Plot boundary
    canvas.drawRect(
      Rect.fromLTWH(sx(0), sy(D), W, D),
      Paint()
        ..color = Colors.transparent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..color = const Color(0xFF6B7280),
    );

    // Walls
    final wallPaint = Paint()
      ..color = wallColor
      ..style = PaintingStyle.fill;

    final wallsMap = <String, WallModel>{};
    for (final wall in plan.walls) {
      wallsMap[wall.id] = wall;
      final x1 = wall.rect[0];
      final y1 = wall.rect[1];
      final x2 = wall.rect[2];
      final y2 = wall.rect[3];
      canvas.drawRect(
        Rect.fromLTWH(sx(x1), sy(y2), x2 - x1, y2 - y1),
        wallPaint,
      );
    }

    // Door openings (cut through walls)
    for (final door in plan.doors) {
      final wall = wallsMap[door.wallId];
      if (wall == null) continue;

      final x1 = wall.rect[0];
      final y1 = wall.rect[1];
      final x2 = wall.rect[2];
      final y2 = wall.rect[3];
      final a = door.openingInterval[0];
      final b = door.openingInterval[1];

      final doorCutPaint = Paint()
        ..color = bgColor
        ..strokeWidth = (x2 - x1 <= y2 - y1) ? (x2 - x1) + 55 : (y2 - y1) + 55
        ..strokeCap = StrokeCap.butt;

      if (x2 - x1 <= y2 - y1) {
        // Vertical wall
        final cx = (x1 + x2) / 2;
        canvas.drawLine(
          Offset(sx(cx), sy(a)),
          Offset(sx(cx), sy(b)),
          doorCutPaint,
        );
      } else {
        // Horizontal wall
        final cy = (y1 + y2) / 2;
        canvas.drawLine(
          Offset(sx(a), sy(cy)),
          Offset(sx(b), sy(cy)),
          doorCutPaint,
        );
      }
    }

    // Window symbols
    for (final window in plan.windows) {
      final wall = wallsMap[window.wallId];
      if (wall == null) continue;

      final x1 = wall.rect[0];
      final y1 = wall.rect[1];
      final x2 = wall.rect[2];
      final y2 = wall.rect[3];
      final a = window.absoluteInterval[0];
      final b = window.absoluteInterval[1];

      final windowBgPaint = Paint()
        ..color = bgColor
        ..strokeWidth = (x2 - x1 <= y2 - y1) ? (x2 - x1) + 45 : (y2 - y1) + 45;

      final windowLinePaint = Paint()
        ..color = const Color(0xFF64748B)
        ..strokeWidth = 14;

      if (x2 - x1 <= y2 - y1) {
        // Vertical wall
        final cx = (x1 + x2) / 2;
        canvas.drawLine(Offset(sx(cx), sy(a)), Offset(sx(cx), sy(b)), windowBgPaint);
        // Parallel lines for window symbol
        for (final off in [-45.0, 45.0]) {
          canvas.drawLine(
            Offset(sx(cx + off), sy(a)),
            Offset(sx(cx + off), sy(b)),
            windowLinePaint,
          );
        }
      } else {
        // Horizontal wall
        final cy = (y1 + y2) / 2;
        canvas.drawLine(Offset(sx(a), sy(cy)), Offset(sx(b), sy(cy)), windowBgPaint);
        for (final off in [-45.0, 45.0]) {
          canvas.drawLine(
            Offset(sx(a), sy(cy + off)),
            Offset(sx(b), sy(cy + off)),
            windowLinePaint,
          );
        }
      }
    }

    // Rooms
    final roomPaint = Paint()
      ..color = Colors.transparent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = const Color(0xFFC4C7CC);

    for (final room in plan.rooms) {
      final x1 = room.clearBounds[0];
      final y1 = room.clearBounds[1];
      final x2 = room.clearBounds[2];
      final y2 = room.clearBounds[3];

      // Dashed room boundary
      _drawDashedRect(
        canvas,
        Rect.fromLTWH(sx(x1), sy(y2), x2 - x1, y2 - y1),
        roomPaint,
        dashWidth: 55,
        dashSpace: 45,
      );

      // Room label
      final cx = room.textXY?[0] ?? (x1 + x2) / 2;
      final cy = room.textXY?[1] ?? (y1 + y2) / 2;

      _drawText(
        canvas,
        room.label,
        Offset(sx(cx), sy(cy) - 20),
        fontSize: 92,
        color: const Color(0xFF111827),
        bold: true,
        center: true,
      );

      // Room dimensions
      final dims = room.expectedDimensions;
      final dimText = '${dims?['width']?.toInt() ?? (x2 - x1).toInt()} × '
          '${dims?['depth']?.toInt() ?? (y2 - y1).toInt()} mm';
      _drawText(
        canvas,
        dimText,
        Offset(sx(cx), sy(cy) + 105),
        fontSize: 68,
        color: const Color(0xFF374151),
        center: true,
      );
    }

    // Furniture
    final furnPaint = Paint()..color = furnColor;
    final furnStroke = Paint()
      ..color = const Color(0xFF334155)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15;

    for (final item in plan.furniture) {
      if (item.bounds == null) continue;

      final x1 = item.bounds![0];
      final y1 = item.bounds![1];
      final x2 = item.bounds![2];
      final y2 = item.bounds![3];

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(sx(x1), sy(y2), x2 - x1, y2 - y1),
        const Radius.circular(30),
      );
      canvas.drawRRect(rect, furnPaint);
      canvas.drawRRect(rect, furnStroke);

      // Type-specific symbols
      _drawFurnitureSymbol(canvas, item.type, sx(x1), sy(y2), x2 - x1, y2 - y1);
    }

    // Door swings
    for (final door in plan.doors) {
      final hx = door.hingeXY[0];
      final hy = door.hingeXY[1];
      final width = door.width;
      final orient = door.orientation;

      final doorLeafPaint = Paint()
        ..color = const Color(0xFF111827)
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round;

      final doorArcPaint = Paint()
        ..color = const Color(0xFF64748B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10;

      if (orient == 'horizontal') {
        canvas.drawLine(
          Offset(sx(hx), sy(hy)),
          Offset(sx(hx + width), sy(hy)),
          doorLeafPaint,
        );
        final arcPath = Path()
          ..moveTo(sx(hx + width), sy(hy))
          ..arcToPoint(
            Offset(sx(hx), sy(hy - width)),
            radius: Radius.circular(width),
          );
        canvas.drawPath(arcPath, doorArcPaint);
      } else {
        canvas.drawLine(
          Offset(sx(hx), sy(hy)),
          Offset(sx(hx), sy(hy + width)),
          doorLeafPaint,
        );
        final arcPath = Path()
          ..moveTo(sx(hx), sy(hy + width))
          ..arcToPoint(
            Offset(sx(hx + width), sy(hy)),
            radius: Radius.circular(width),
          );
        canvas.drawPath(arcPath, doorArcPaint);
      }
    }

    // Overall dimensions
    final dimPaint = Paint()
      ..color = const Color(0xFF374151)
      ..strokeWidth = 12;

    final dy = oy + D + 250;
    canvas.drawLine(Offset(sx(0), dy), Offset(sx(W), dy), dimPaint);
    for (final x in [0.0, W]) {
      canvas.drawLine(Offset(sx(x), dy - 70), Offset(sx(x), dy + 70), dimPaint);
    }
    _drawText(
      canvas,
      '${W.toInt()} mm (${(W / 304.8).toStringAsFixed(1)} ft)',
      Offset(sx(W / 2), dy - 30),
      fontSize: 90,
      color: const Color(0xFF111827),
      center: true,
    );

    final dx = ox - 250;
    final my = oy + D / 2;
    canvas.drawLine(Offset(dx, oy), Offset(dx, oy + D), dimPaint);
    for (final y in [0.0, D]) {
      canvas.drawLine(Offset(dx - 70, sy(y)), Offset(dx + 70, sy(y)), dimPaint);
    }

    canvas.save();
    canvas.translate(dx - 35, my);
    canvas.rotate(-math.pi / 2);
    _drawText(
      canvas,
      '${D.toInt()} mm (${(D / 304.8).toStringAsFixed(1)} ft)',
      Offset.zero,
      fontSize: 90,
      color: const Color(0xFF111827),
      center: true,
    );
    canvas.restore();

    // North arrow
    final nx = ox + W + 300;
    final ny = oy + 650;
    _drawText(
      canvas,
      'N',
      Offset(nx, ny - 100),
      fontSize: 130,
      color: const Color(0xFF111827),
      bold: true,
      center: true,
    );

    final arrowPath = Path()
      ..moveTo(nx, ny - 70)
      ..lineTo(nx - 60, ny + 60)
      ..lineTo(nx, ny + 30)
      ..lineTo(nx + 60, ny + 60)
      ..close();

    canvas.drawPath(arrowPath, Paint()..color = accentColor);
    canvas.drawPath(
      arrowPath,
      Paint()
        ..color = const Color(0xFF111827)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8,
    );

    // Footer
    _drawText(
      canvas,
      'CONCEPT ONLY • Verify room access, openings, setbacks and local rules.',
      Offset(size.width / 2, size.height - 190),
      fontSize: 70,
      color: const Color(0xFF7F1D1D),
      center: true,
    );

    _drawText(
      canvas,
      plan.project.branding,
      Offset(size.width / 2, size.height - 60),
      fontSize: 80,
      color: const Color(0xFF374151),
      center: true,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset position, {
    required double fontSize,
    required Color color,
    bool bold = false,
    bool center = false,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          color: color,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          fontFamily: 'Arial',
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: center ? TextAlign.center : TextAlign.left,
    );
    textPainter.layout();

    final offset = center
        ? Offset(position.dx - textPainter.width / 2, position.dy - textPainter.height / 2)
        : position;

    textPainter.paint(canvas, offset);
  }

  void _drawDashedRect(Canvas canvas, Rect rect, Paint paint,
      {required double dashWidth, required double dashSpace}) {
    final path = Path()..addRect(rect);
    _drawDashedPath(canvas, path, paint, dashWidth: dashWidth, dashSpace: dashSpace);
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint,
      {required double dashWidth, required double dashSpace}) {
    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final nextDistance = distance + dashWidth;
        final segment = metric.extractPath(distance, nextDistance);
        canvas.drawPath(segment, paint);
        distance = nextDistance + dashSpace;
      }
    }
  }

  void _drawFurnitureSymbol(
      Canvas canvas, String type, double x, double y, double w, double h) {
    final paint = Paint()
      ..color = const Color(0xFF64748B)
      ..strokeWidth = 12;

    switch (type.toUpperCase()) {
      case 'BED':
        canvas.drawLine(Offset(x + 60, y + h - 220), Offset(x + w - 60, y + h - 220), paint);
        canvas.drawRect(
          Rect.fromLTWH(x + 55, y + h - 205, math.min(260, w - 110), 140),
          Paint()..color = Colors.white,
        );
        canvas.drawRect(
          Rect.fromLTWH(x + 55, y + h - 205, math.min(260, w - 110), 140),
          Paint()
            ..color = const Color(0xFF64748B)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 8,
        );
        break;

      case 'SOFA':
        canvas.drawLine(Offset(x + 60, y + h - 80), Offset(x + w - 60, y + h - 80), paint);
        break;

      case 'WC':
        final r = math.min(w, h) * 0.28;
        canvas.drawCircle(
          Offset(x + w / 2, y + h / 2),
          r,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          Offset(x + w / 2, y + h / 2),
          r,
          Paint()
            ..color = const Color(0xFF334155)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 12,
        );
        break;

      case 'BASIN':
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x + w / 2, y + h / 2),
            width: w * 0.7,
            height: h * 0.7,
          ),
          Paint()..color = Colors.white,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x + w / 2, y + h / 2),
            width: w * 0.7,
            height: h * 0.7,
          ),
          Paint()
            ..color = const Color(0xFF334155)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 10,
        );
        break;

      case 'WARDROBE':
        canvas.drawLine(Offset(x + w / 2, y), Offset(x + w / 2, y + h), paint);
        break;

      case 'DINING_TABLE':
        final tp = TextPainter(
          text: const TextSpan(
            text: 'TABLE',
            style: TextStyle(fontSize: 70, color: Color(0xFF334155)),
          ),
          textDirection: TextDirection.ltr,
        );
        tp.layout();
        tp.paint(canvas, Offset(x + w / 2 - tp.width / 2, y + h / 2 - tp.height / 2));
        break;
    }
  }

  Color _parseColor(String hexColor) {
    final hex = hexColor.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  @override
  bool shouldRepaint(ArchitecturalPlanPainter oldDelegate) => true;
}
