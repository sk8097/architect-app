import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../services/advanced_layout_engine.dart';
import '../services/renderer/architectural_plan_painter.dart';
import '../utils/theme.dart';

class AdvancedResultScreen extends StatelessWidget {
  const AdvancedResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (state.site == null || state.building == null || state.program == null || state.byeLaws == null) {
      return const Center(
        child: Text('Missing data. Please complete all previous steps.'),
      );
    }

    // Generate advanced architectural plan
    final plan = AdvancedLayoutEngine.generate(
      site: state.site!,
      building: state.building!,
      program: state.program!,
      byeLaws: state.byeLaws!,
      projectName: state.project?.projectName ?? 'Untitled Project',
      bhk: _calculateBHK(state.program!),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Professional Floor Plan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Export',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('DXF/PDF export coming in Phase 2')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Professional architectural plan
            Container(
              color: Colors.white,
              child: InteractiveViewer(
                boundaryMargin: const EdgeInsets.all(20),
                minScale: 0.5,
                maxScale: 4.0,
                child: AspectRatio(
                  aspectRatio: 1.0,
                  child: CustomPaint(
                    painter: ArchitecturalPlanPainter(
                      plan: plan,
                      scale: 1.0,
                    ),
                  ),
                ),
              ),
            ),

            // Stats & Info
            Container(
              color: AppTheme.bgDark,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Project Details',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 16),
                  _InfoCard(
                    icon: Icons.home_work,
                    title: 'Plot Size',
                    value: '${state.site!.plotWidth.toStringAsFixed(0)} × ${state.site!.plotDepth.toStringAsFixed(0)} ft',
                  ),
                  _InfoCard(
                    icon: Icons.layers,
                    title: 'Rooms',
                    value: '${plan.rooms.length} spaces',
                  ),
                  _InfoCard(
                    icon: Icons.door_front_door,
                    title: 'Doors & Windows',
                    value: '${plan.doors.length} doors, ${plan.windows.length} windows',
                  ),
                  _InfoCard(
                    icon: Icons.chair,
                    title: 'Furniture',
                    value: '${plan.furniture.length} items',
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Features',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  _FeatureChip(icon: Icons.check_circle, text: 'Proper wall thickness (9" outer, 4.5" inner)'),
                  _FeatureChip(icon: Icons.check_circle, text: 'Door swings with arcs'),
                  _FeatureChip(icon: Icons.check_circle, text: 'Window symbols'),
                  _FeatureChip(icon: Icons.check_circle, text: 'Furniture placement'),
                  _FeatureChip(icon: Icons.check_circle, text: 'Dimension lines'),
                  _FeatureChip(icon: Icons.check_circle, text: 'North arrow'),
                  _FeatureChip(icon: Icons.check_circle, text: 'Professional title block'),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A1416),
                      border: Border.all(color: const Color(0xFF5C2226)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.warning_amber, size: 20, color: Color(0xFFFFB3AE)),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'CONCEPT DRAFT • Verify dimensions, access, openings, setbacks and local building codes before construction.',
                            style: TextStyle(fontSize: 11, color: Color(0xFFFFB3AE)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 90),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xEE12141A),
          border: Border(top: BorderSide(color: AppTheme.lineDark)),
        ),
        padding: const EdgeInsets.all(10),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => state.previousStep(),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Back'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Phase 2: DXF export + PDF preview coming tomorrow!'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: const Icon(Icons.download, size: 18),
                  label: const Text('Export DXF/PDF'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _calculateBHK(program) {
    int bedrooms = 0;
    for (final room in program.rooms) {
      if (room.name.toLowerCase().contains('bedroom')) {
        bedrooms += room.count as int;
      }
    }
    return bedrooms;
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.lineDark),
            ),
            child: Icon(icon, size: 20, color: AppTheme.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.success),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
