import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../utils/theme.dart';
import '../models/site_model.dart';
import '../models/bye_laws_model.dart';

class SiteScreen extends StatefulWidget {
  const SiteScreen({super.key});

  @override
  State<SiteScreen> createState() => _SiteScreenState();
}

class _SiteScreenState extends State<SiteScreen> {
  late TextEditingController _widthCtrl;
  late TextEditingController _depthCtrl;
  late TextEditingController _roadWidthCtrl;
  late TextEditingController _northAngleCtrl;
  late TextEditingController _frontSetbackCtrl;
  late TextEditingController _rearSetbackCtrl;
  late TextEditingController _sideSetbackCtrl;
  late TextEditingController _gcCtrl;
  late TextEditingController _farCtrl;
  late TextEditingController _maxHeightCtrl;
  late TextEditingController _parkingECSCtrl;

  String _plotShape = 'rect';
  String _roadSide = 'E';
  String _facing = 'E';
  bool _vastu = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    final site = state.site ?? SiteModel();
    final bylaws = state.byeLaws ?? ByeLawsModel();

    _widthCtrl = TextEditingController(text: site.plotWidth.toString());
    _depthCtrl = TextEditingController(text: site.plotDepth.toString());
    _roadWidthCtrl = TextEditingController(text: site.roadWidth.toString());
    _northAngleCtrl = TextEditingController(text: site.northAngle.toString());
    _frontSetbackCtrl = TextEditingController(text: site.frontSetback?.toString() ?? '');
    _rearSetbackCtrl = TextEditingController(text: site.rearSetback?.toString() ?? '');
    _sideSetbackCtrl = TextEditingController(text: site.sideSetback?.toString() ?? '');

    _gcCtrl = TextEditingController(text: bylaws.groundCoverage?.toString() ?? '');
    _farCtrl = TextEditingController(text: bylaws.far?.toString() ?? '');
    _maxHeightCtrl = TextEditingController(text: bylaws.maxHeight?.toString() ?? '');
    _parkingECSCtrl = TextEditingController(text: bylaws.parkingECS?.toString() ?? '');

    _plotShape = site.plotShape;
    _roadSide = site.roadSide;
    _facing = site.facing;
    _vastu = site.vastuEnabled;
  }

  @override
  void dispose() {
    _widthCtrl.dispose();
    _depthCtrl.dispose();
    _roadWidthCtrl.dispose();
    _northAngleCtrl.dispose();
    _frontSetbackCtrl.dispose();
    _rearSetbackCtrl.dispose();
    _sideSetbackCtrl.dispose();
    _gcCtrl.dispose();
    _farCtrl.dispose();
    _maxHeightCtrl.dispose();
    _parkingECSCtrl.dispose();
    super.dispose();
  }

  void _saveData() {
    final state = context.read<AppState>();

    final site = SiteModel(
      plotWidth: double.tryParse(_widthCtrl.text) ?? 30,
      plotDepth: double.tryParse(_depthCtrl.text) ?? 40,
      plotShape: _plotShape,
      roadSide: _roadSide,
      roadWidth: double.tryParse(_roadWidthCtrl.text) ?? 30,
      facing: _facing,
      northAngle: double.tryParse(_northAngleCtrl.text) ?? 0,
      vastuEnabled: _vastu,
      frontSetback: double.tryParse(_frontSetbackCtrl.text),
      rearSetback: double.tryParse(_rearSetbackCtrl.text),
      sideSetback: double.tryParse(_sideSetbackCtrl.text),
    );

    final bylaws = ByeLawsModel(
      groundCoverage: double.tryParse(_gcCtrl.text),
      far: double.tryParse(_farCtrl.text),
      maxHeight: double.tryParse(_maxHeightCtrl.text),
      parkingECS: double.tryParse(_parkingECSCtrl.text),
    );

    state.updateSite(site);
    state.updateByeLaws(bylaws);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _saveData();
        return true;
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Site & bye-laws', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 4),
            Text(
              'Plot size aur aapke city ke bye-law numbers. Blank = NBC generic + warning.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),

            // Plot section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionHeader('Plot'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _widthCtrl,
                            decoration: const InputDecoration(labelText: 'Width (road side) ft'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _saveData(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _depthCtrl,
                            decoration: const InputDecoration(labelText: 'Depth ft'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _saveData(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _plotShape,
                            decoration: const InputDecoration(labelText: 'Shape'),
                            items: const [
                              DropdownMenuItem(value: 'rect', child: Text('Rectangular')),
                              DropdownMenuItem(value: 'corner', child: Text('Corner (2 roads)')),
                              DropdownMenuItem(value: 'L', child: Text('L-shape')),
                            ],
                            onChanged: (val) {
                              setState(() => _plotShape = val!);
                              _saveData();
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _roadSide,
                            decoration: const InputDecoration(labelText: 'Road side'),
                            items: const [
                              DropdownMenuItem(value: 'N', child: Text('North')),
                              DropdownMenuItem(value: 'S', child: Text('South')),
                              DropdownMenuItem(value: 'E', child: Text('East')),
                              DropdownMenuItem(value: 'W', child: Text('West')),
                            ],
                            onChanged: (val) {
                              setState(() => _roadSide = val!);
                              _saveData();
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _roadWidthCtrl,
                            decoration: const InputDecoration(labelText: 'Road width ft'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _saveData(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _facing,
                            decoration: const InputDecoration(labelText: 'Facing'),
                            items: const [
                              DropdownMenuItem(value: 'N', child: Text('North')),
                              DropdownMenuItem(value: 'S', child: Text('South')),
                              DropdownMenuItem(value: 'E', child: Text('East')),
                              DropdownMenuItem(value: 'W', child: Text('West')),
                            ],
                            onChanged: (val) {
                              setState(() => _facing = val!);
                              _saveData();
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _northAngleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'North angle °',
                        hintText: '0 = North up',
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _saveData(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Bye-laws section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionHeader('Your bye-laws (editable)'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _frontSetbackCtrl,
                            decoration: const InputDecoration(labelText: 'Front setback ft'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _saveData(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _rearSetbackCtrl,
                            decoration: const InputDecoration(labelText: 'Rear setback ft'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _saveData(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _sideSetbackCtrl,
                            decoration: const InputDecoration(labelText: 'Side setback ft'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _saveData(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _gcCtrl,
                            decoration: const InputDecoration(labelText: 'Ground coverage %'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _saveData(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _farCtrl,
                            decoration: const InputDecoration(labelText: 'FAR'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _saveData(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _maxHeightCtrl,
                            decoration: const InputDecoration(labelText: 'Max height ft'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _saveData(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _parkingECSCtrl,
                            decoration: const InputDecoration(labelText: 'Parking ECS'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _saveData(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(flex: 2, child: SizedBox()),
                      ],
                    ),
                    const SizedBox(height: 10),
                    CheckboxListTile(
                      value: _vastu,
                      onChanged: (val) {
                        setState(() => _vastu = val ?? false);
                        _saveData();
                      },
                      title: const Text(
                        'Vastu on (NE pooja, SE kitchen, SW master, entry direction)',
                        style: TextStyle(fontSize: 13),
                      ),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 90),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontSize: 13,
        letterSpacing: 0.6,
        color: AppTheme.textSecondary,
      ),
    );
  }
}
