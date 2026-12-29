import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../services/layout_engine.dart';
import '../utils/theme.dart';
import 'dart:math' as math;

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (state.site == null || state.building == null || state.program == null || state.byeLaws == null) {
      return const Center(
        child: Text('Missing data. Please complete all previous steps.'),
      );
    }

    final result = LayoutEngine.generate(
      site: state.site!,
      building: state.building!,
      program: state.program!,
      byeLaws: state.byeLaws!,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Plan ready', style: Theme.of(context).textTheme.displaySmall),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        style: Theme.of(context).textTheme.bodyMedium,
                        children: [
                          const TextSpan(text: 'Auto-generated preview — deterministic. '),
                          TextSpan(
                            text: state.project?.subCategory ?? '',
                            style: const TextStyle(
                              color: AppTheme.success,
                              fontSize: 11,
                              backgroundColor: Color(0xFF132417),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Errors
          if (result.errors.isNotEmpty)
            ...result.errors.map((e) => _AlertBox(
                  message: e,
                  type: _AlertType.error,
                )),

          // Warnings
          if (result.warnings.isNotEmpty)
            ...result.warnings.take(4).map((w) => _AlertBox(
                  message: w,
                  type: _AlertType.warning,
                )),

          // Success
          if (result.errors.isEmpty)
            const _AlertBox(
              message: '✔ No blocking errors',
              type: _AlertType.success,
            ),

          const SizedBox(height: 16),

          // Plan preview
          _PlanPreview(result: result),

          const SizedBox(height: 16),

          // Stats
          _StatsGrid(result: result),

          const SizedBox(height: 16),

          // Actions
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Download DXF → AutoCAD me khulega (mm units, layers: WALL, ROOM, TEXT, PLOT).',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: result.errors.isEmpty
                              ? () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('DXF export will be implemented in Phase 2'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                }
                              : null,
                          icon: const Icon(Icons.download, size: 18),
                          label: const Text('Export DXF'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: result.errors.isEmpty
                              ? () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('PDF preview will be implemented in Phase 2'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                }
                              : null,
                          icon: const Icon(Icons.picture_as_pdf, size: 18),
                          label: const Text('Preview PDF'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 90),
        ],
      ),
    );
  }
}

enum _AlertType { error, warning, success }

class _AlertBox extends StatelessWidget {
  final String message;
  final _AlertType type;

  const _AlertBox({required this.message, required this.type});

  @override
  Widget build(BuildContext context) {
    Color bgColor, borderColor, textColor;
    IconData icon;

    switch (type) {
      case _AlertType.error:
        bgColor = const Color(0xFF2A1416);
        borderColor = const Color(0xFF5C2226);
        textColor = const Color(0xFFFFB3AE);
        icon = Icons.close;
        break;
      case _AlertType.warning:
        bgColor = const Color(0xFF2A2413);
        borderColor = const Color(0xFF5C4B1C);
        textColor = const Color(0xFFF0D58A);
        icon = Icons.warning_amber;
        break;
      case _AlertType.success:
        bgColor = const Color(0xFF132417);
        borderColor = const Color(0xFF234D2E);
        textColor = const Color(0xFF9BE3AC);
        icon = Icons.check;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 12, color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanPreview extends StatelessWidget {
  final LayoutResult result;

  const _PlanPreview({required this.result});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: AspectRatio(
          aspectRatio: result.plotWidth / result.plotDepth,
          child: CustomPaint(
            painter: _PlanPainter(result),
          ),
        ),
      ),
    );
  }
}

class _PlanPainter extends CustomPainter {
  final LayoutResult result;

  _PlanPainter(this.result);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / result.plotWidth,
      size.height / result.plotDepth,
    );

    // Plot boundary
    final plotPaint = Paint()
      ..color = const Color(0xFF5C6475)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, result.plotWidth * scale, result.plotDepth * scale),
      plotPaint,
    );

    // Building boundary
    final buildingX = result.sideSetback * scale;
    final buildingY = result.frontSetback * scale;
    final buildingW = result.buildingWidth * scale;
    final buildingD = result.buildingDepth * scale;

    final buildingPaint = Paint()
      ..color = AppTheme.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawRect(
      Rect.fromLTWH(buildingX, buildingY, buildingW, buildingD),
      buildingPaint,
    );

    // Rooms
    final roomColors = [
      const Color(0xFF1E2634),
      const Color(0xFF222B3A),
      const Color(0xFF1C2430),
      const Color(0xFF252E3D),
    ];

    for (int i = 0; i < result.rooms.length; i++) {
      final room = result.rooms[i];
      final roomX = buildingX + (room.x * scale);
      final roomY = buildingY + (room.y * scale);
      final roomW = room.width * scale;
      final roomD = room.depth * scale;

      // Room fill
      final roomFillPaint = Paint()
        ..color = roomColors[i % roomColors.length]
        ..style = PaintingStyle.fill;

      canvas.drawRect(
        Rect.fromLTWH(roomX, roomY, roomW, roomD),
        roomFillPaint,
      );

      // Room border
      final roomBorderPaint = Paint()
        ..color = const Color(0xFF39445A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;

      canvas.drawRect(
        Rect.fromLTWH(roomX, roomY, roomW, roomD),
        roomBorderPaint,
      );

      // Room name
      final textPainter = TextPainter(
        text: TextSpan(
          text: room.name,
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: math.min(10, roomW / room.name.length * 1.5),
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          roomX + (roomW - textPainter.width) / 2,
          roomY + (roomD - textPainter.height) / 2 - 6,
        ),
      );

      // Room size
      final sizePainter = TextPainter(
        text: TextSpan(
          text: '${room.width.toStringAsFixed(0)}×${room.depth.toStringAsFixed(0)}',
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 8,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      sizePainter.layout();
      sizePainter.paint(
        canvas,
        Offset(
          roomX + (roomW - sizePainter.width) / 2,
          roomY + (roomD - sizePainter.height) / 2 + 6,
        ),
      );
    }

    // North arrow
    final arrowX = size.width - 20;
    final arrowY = 20;
    final arrowPaint = Paint()
      ..color = AppTheme.accent
      ..style = PaintingStyle.fill;

    final arrowPath = Path()
      ..moveTo(arrowX, arrowY)
      ..lineTo(arrowX + 5, arrowY + 16)
      ..lineTo(arrowX, arrowY + 12)
      ..lineTo(arrowX - 5, arrowY + 16)
      ..close();

    canvas.drawPath(arrowPath, arrowPaint);

    final nPainter = TextPainter(
      text: const TextSpan(
        text: 'N',
        style: TextStyle(color: AppTheme.accent, fontSize: 10, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    );
    nPainter.layout();
    nPainter.paint(canvas, Offset(arrowX - 4, arrowY.toDouble() + 20));
  }

  @override
  bool shouldRepaint(_PlanPainter oldDelegate) => false;
}

class _StatsGrid extends StatelessWidget {
  final LayoutResult result;

  const _StatsGrid({required this.result});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      children: [
        _StatCard(
          label: 'Plot area sqft',
          value: result.plotArea.toStringAsFixed(0),
        ),
        _StatCard(
          label: 'Footprint sqft',
          value: result.buildingFootprint.toStringAsFixed(0),
        ),
        _StatCard(
          label: 'Coverage',
          value: '${result.coveragePercent.toStringAsFixed(1)}%',
        ),
        _StatCard(
          label: 'Rooms total sqft',
          value: result.totalRoomArea.toStringAsFixed(0),
        ),
        _StatCard(
          label: 'Building W × D',
          value:
              '${result.buildingWidth.toStringAsFixed(0)} × ${result.buildingDepth.toStringAsFixed(0)}',
        ),
        _StatCard(
          label: 'Spaces placed',
          value: result.rooms.length.toString(),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
