import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../utils/theme.dart';
import '../models/building_model.dart';

class BuildingScreen extends StatefulWidget {
  const BuildingScreen({super.key});

  @override
  State<BuildingScreen> createState() => _BuildingScreenState();
}

class _BuildingScreenState extends State<BuildingScreen> {
  late TextEditingController _floorHeightCtrl;
  late TextEditingController _plinthHeightCtrl;
  late TextEditingController _stairWidthCtrl;
  late TextEditingController _carParkingCtrl;
  late TextEditingController _bikeParkingCtrl;

  String _structureType = 'rcc';
  String _floors = 'G';
  String _staircaseType = 'dog-legged';
  String _liftType = 'none';
  String _parkingType = 'covered';

  @override
  void initState() {
    super.initState();
    final building = context.read<AppState>().building ?? BuildingModel();

    _floorHeightCtrl = TextEditingController(text: building.floorHeight.toString());
    _plinthHeightCtrl = TextEditingController(text: building.plinthHeight.toString());
    _stairWidthCtrl = TextEditingController(text: building.staircaseWidth.toString());
    _carParkingCtrl = TextEditingController(text: building.carParking.toString());
    _bikeParkingCtrl = TextEditingController(text: building.bikeParking.toString());

    _structureType = building.structureType;
    _floors = building.floors;
    _staircaseType = building.staircaseType;
    _liftType = building.liftType;
    _parkingType = building.parkingType;
  }

  @override
  void dispose() {
    _floorHeightCtrl.dispose();
    _plinthHeightCtrl.dispose();
    _stairWidthCtrl.dispose();
    _carParkingCtrl.dispose();
    _bikeParkingCtrl.dispose();
    super.dispose();
  }

  void _saveData() {
    final state = context.read<AppState>();

    final building = BuildingModel(
      structureType: _structureType,
      floors: _floors,
      floorHeight: double.tryParse(_floorHeightCtrl.text) ?? 10,
      plinthHeight: double.tryParse(_plinthHeightCtrl.text) ?? 1.5,
      staircaseType: _staircaseType,
      staircaseWidth: double.tryParse(_stairWidthCtrl.text) ?? 3,
      liftType: _liftType,
      carParking: int.tryParse(_carParkingCtrl.text) ?? 1,
      bikeParking: int.tryParse(_bikeParkingCtrl.text) ?? 2,
      parkingType: _parkingType,
    );

    state.updateBuilding(building);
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
            Text('Structure & building', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 4),
            Text(
              'Wall thickness, floor height, stair, lift — sab auto but editable.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _structureType,
                            decoration: const InputDecoration(labelText: 'Structure'),
                            items: const [
                              DropdownMenuItem(
                                value: 'rcc',
                                child: Text('RCC frame (ext 9", int 4.5")'),
                              ),
                              DropdownMenuItem(
                                value: 'load-bearing',
                                child: Text('Load-bearing (9" walls)'),
                              ),
                            ],
                            onChanged: (val) {
                              setState(() => _structureType = val!);
                              _saveData();
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _floors,
                            decoration: const InputDecoration(labelText: 'Floors'),
                            items: const [
                              DropdownMenuItem(value: 'G', child: Text('G')),
                              DropdownMenuItem(value: 'G+1', child: Text('G+1')),
                              DropdownMenuItem(value: 'G+2', child: Text('G+2')),
                              DropdownMenuItem(value: 'G+3', child: Text('G+3')),
                              DropdownMenuItem(value: 'G+4', child: Text('G+4')),
                              DropdownMenuItem(value: 'G+5', child: Text('G+5')),
                            ],
                            onChanged: (val) {
                              setState(() => _floors = val!);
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
                          child: TextField(
                            controller: _floorHeightCtrl,
                            decoration: const InputDecoration(labelText: 'Floor height ft'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _saveData(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _plinthHeightCtrl,
                            decoration: const InputDecoration(labelText: 'Plinth height ft'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _saveData(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _stairWidthCtrl,
                            decoration: const InputDecoration(labelText: 'Stair width ft'),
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
                          child: DropdownButtonFormField<String>(
                            value: _staircaseType,
                            decoration: const InputDecoration(labelText: 'Staircase type'),
                            items: const [
                              DropdownMenuItem(value: 'dog-legged', child: Text('Dog-legged')),
                              DropdownMenuItem(value: 'straight', child: Text('Straight')),
                              DropdownMenuItem(value: 'open-well', child: Text('Open-well')),
                            ],
                            onChanged: (val) {
                              setState(() => _staircaseType = val!);
                              _saveData();
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _liftType,
                            decoration: const InputDecoration(labelText: 'Lift'),
                            items: const [
                              DropdownMenuItem(value: 'none', child: Text('None')),
                              DropdownMenuItem(value: '6', child: Text('6 person')),
                              DropdownMenuItem(value: '8', child: Text('8 person')),
                              DropdownMenuItem(value: '13', child: Text('13 person')),
                            ],
                            onChanged: (val) {
                              setState(() => _liftType = val!);
                              _saveData();
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _parkingType,
                            decoration: const InputDecoration(labelText: 'Parking type'),
                            items: const [
                              DropdownMenuItem(value: 'covered', child: Text('Covered')),
                              DropdownMenuItem(value: 'open', child: Text('Open')),
                            ],
                            onChanged: (val) {
                              setState(() => _parkingType = val!);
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
                          child: TextField(
                            controller: _carParkingCtrl,
                            decoration: const InputDecoration(labelText: 'Cars'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _saveData(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _bikeParkingCtrl,
                            decoration: const InputDecoration(labelText: 'Bikes'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => _saveData(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(child: SizedBox()),
                      ],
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
