import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../utils/theme.dart';
import '../models/room_model.dart';
import '../models/program_model.dart';

class ProgramScreen extends StatefulWidget {
  const ProgramScreen({super.key});

  @override
  State<ProgramScreen> createState() => _ProgramScreenState();
}

class _ProgramScreenState extends State<ProgramScreen> {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final subCategory = state.project?.subCategory ?? '';

    if (subCategory == 'Apartment Building') {
      return _ApartmentProgramForm();
    } else if (subCategory == 'Hostel / PG') {
      return _HostelProgramForm();
    } else {
      return _HouseProgramForm();
    }
  }
}

// House program (1RK to Farmhouse)
class _HouseProgramForm extends StatefulWidget {
  @override
  State<_HouseProgramForm> createState() => _HouseProgramFormState();
}

class _HouseProgramFormState extends State<_HouseProgramForm> {
  void _addRoom() {
    final state = context.read<AppState>();
    final rooms = List<RoomModel>.from(state.program?.rooms ?? []);
    rooms.add(RoomModel(name: 'Extra room', width: 10, depth: 10));
    state.updateProgram(ProgramModel(rooms: rooms));
  }

  void _updateRoom(int index, RoomModel room) {
    final state = context.read<AppState>();
    final rooms = List<RoomModel>.from(state.program?.rooms ?? []);
    rooms[index] = room;
    state.updateProgram(ProgramModel(rooms: rooms));
  }

  void _removeRoom(int index) {
    final state = context.read<AppState>();
    final rooms = List<RoomModel>.from(state.program?.rooms ?? []);
    rooms.removeAt(index);
    state.updateProgram(ProgramModel(rooms: rooms));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final rooms = state.program?.rooms ?? [];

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
                    Text('Program — ${state.project?.subCategory}',
                        style: Theme.of(context).textTheme.displaySmall),
                    const SizedBox(height: 4),
                    Text(
                      'Sizes auto hain (standard). Count/size change karo to layout regenerate hoga.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF26303F),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Auto',
                  style: TextStyle(fontSize: 10, color: AppTheme.blue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader('Rooms'),
                  const SizedBox(height: 10),
                  // Header row
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: const [
                        Expanded(flex: 3, child: Text('Room', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary))),
                        SizedBox(width: 8),
                        Expanded(child: Text('Count', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary))),
                        SizedBox(width: 8),
                        Expanded(child: Text('Width ft', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary))),
                        SizedBox(width: 8),
                        Expanded(child: Text('Depth ft', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary))),
                        SizedBox(width: 40),
                      ],
                    ),
                  ),
                  // Room rows
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: rooms.length,
                    itemBuilder: (context, index) {
                      return _RoomRow(
                        room: rooms[index],
                        onChanged: (room) => _updateRoom(index, room),
                        onRemove: rooms.length > 3 ? () => _removeRoom(index) : null,
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _addRoom,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Extra room'),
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

class _RoomRow extends StatelessWidget {
  final RoomModel room;
  final Function(RoomModel) onChanged;
  final VoidCallback? onRemove;

  const _RoomRow({
    required this.room,
    required this.onChanged,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    room.name,
                    style: const TextStyle(fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (room.needsPlumbing)
                  Container(
                    margin: const EdgeInsets.only(left: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: const Color(0xFF26303F),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'plumbing',
                      style: TextStyle(fontSize: 9, color: AppTheme.blue),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: TextEditingController(text: room.count.toString()),
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
              onChanged: (val) {
                onChanged(room.copyWith(count: int.tryParse(val) ?? room.count));
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: TextEditingController(text: room.width.toString()),
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
              onChanged: (val) {
                onChanged(room.copyWith(width: double.tryParse(val) ?? room.width));
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: TextEditingController(text: room.depth.toString()),
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
              onChanged: (val) {
                onChanged(room.copyWith(depth: double.tryParse(val) ?? room.depth));
              },
            ),
          ),
          SizedBox(
            width: 40,
            child: onRemove != null
                ? IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: onRemove,
                    padding: EdgeInsets.zero,
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

// Apartment program
class _ApartmentProgramForm extends StatefulWidget {
  @override
  State<_ApartmentProgramForm> createState() => _ApartmentProgramFormState();
}

class _ApartmentProgramFormState extends State<_ApartmentProgramForm> {
  late TextEditingController _u1rkCtrl;
  late TextEditingController _u1bhkCtrl;
  late TextEditingController _u2bhkCtrl;
  late TextEditingController _u3bhkCtrl;

  @override
  void initState() {
    super.initState();
    final program = context.read<AppState>().program ?? ProgramModel();
    _u1rkCtrl = TextEditingController(text: (program.unit1RK ?? 0).toString());
    _u1bhkCtrl = TextEditingController(text: (program.unit1BHK ?? 1).toString());
    _u2bhkCtrl = TextEditingController(text: (program.unit2BHK ?? 1).toString());
    _u3bhkCtrl = TextEditingController(text: (program.unit3BHK ?? 0).toString());
  }

  @override
  void dispose() {
    _u1rkCtrl.dispose();
    _u1bhkCtrl.dispose();
    _u2bhkCtrl.dispose();
    _u3bhkCtrl.dispose();
    super.dispose();
  }

  void _save() {
    context.read<AppState>().updateProgram(ProgramModel(
          unit1RK: int.tryParse(_u1rkCtrl.text) ?? 0,
          unit1BHK: int.tryParse(_u1bhkCtrl.text) ?? 1,
          unit2BHK: int.tryParse(_u2bhkCtrl.text) ?? 1,
          unit3BHK: int.tryParse(_u3bhkCtrl.text) ?? 0,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Apartment program', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 4),
          Text('Unit mix per floor + common core.', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader('Units per floor'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _u1rkCtrl, decoration: const InputDecoration(labelText: '1RK ×'), keyboardType: TextInputType.number, onChanged: (_) => _save())),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: _u1bhkCtrl, decoration: const InputDecoration(labelText: '1BHK ×'), keyboardType: TextInputType.number, onChanged: (_) => _save())),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: _u2bhkCtrl, decoration: const InputDecoration(labelText: '2BHK ×'), keyboardType: TextInputType.number, onChanged: (_) => _save())),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _u3bhkCtrl, decoration: const InputDecoration(labelText: '3BHK ×'), keyboardType: TextInputType.number, onChanged: (_) => _save())),
                      const SizedBox(width: 10),
                      const Expanded(flex: 2, child: SizedBox()),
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

// Hostel program
class _HostelProgramForm extends StatefulWidget {
  @override
  State<_HostelProgramForm> createState() => _HostelProgramFormState();
}

class _HostelProgramFormState extends State<_HostelProgramForm> {
  late TextEditingController _roomsCtrl;
  late TextEditingController _bedsCtrl;
  late TextEditingController _widthCtrl;
  late TextEditingController _depthCtrl;
  bool _attachedBath = true;
  bool _mess = true;
  bool _warden = true;
  bool _commonHall = true;

  @override
  void initState() {
    super.initState();
    final program = context.read<AppState>().program ?? ProgramModel();
    _roomsCtrl = TextEditingController(text: (program.hostelRooms ?? 10).toString());
    _bedsCtrl = TextEditingController(text: (program.bedsPerRoom ?? 2).toString());
    _widthCtrl = TextEditingController(text: (program.hostelRoomWidth ?? 10).toString());
    _depthCtrl = TextEditingController(text: (program.hostelRoomDepth ?? 12).toString());
    _attachedBath = program.attachedBathPerRoom ?? true;
    _mess = program.messHall ?? true;
    _warden = program.wardenRoom ?? true;
    _commonHall = program.commonHall ?? true;
  }

  @override
  void dispose() {
    _roomsCtrl.dispose();
    _bedsCtrl.dispose();
    _widthCtrl.dispose();
    _depthCtrl.dispose();
    super.dispose();
  }

  void _save() {
    context.read<AppState>().updateProgram(ProgramModel(
          hostelRooms: int.tryParse(_roomsCtrl.text) ?? 10,
          bedsPerRoom: int.tryParse(_bedsCtrl.text) ?? 2,
          hostelRoomWidth: double.tryParse(_widthCtrl.text) ?? 10,
          hostelRoomDepth: double.tryParse(_depthCtrl.text) ?? 12,
          attachedBathPerRoom: _attachedBath,
          messHall: _mess,
          wardenRoom: _warden,
          commonHall: _commonHall,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hostel / PG program', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 4),
          Text('Rooms, beds, mess, warden, common hall.', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader('Rooms'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _roomsCtrl, decoration: const InputDecoration(labelText: 'Rooms'), keyboardType: TextInputType.number, onChanged: (_) => _save())),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: _bedsCtrl, decoration: const InputDecoration(labelText: 'Beds per room'), keyboardType: TextInputType.number, onChanged: (_) => _save())),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: _widthCtrl, decoration: const InputDecoration(labelText: 'Room W ft'), keyboardType: TextInputType.number, onChanged: (_) => _save())),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _depthCtrl, decoration: const InputDecoration(labelText: 'Room D ft'), keyboardType: TextInputType.number, onChanged: (_) => _save())),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: CheckboxListTile(
                          value: _attachedBath,
                          onChanged: (val) {
                            setState(() => _attachedBath = val ?? true);
                            _save();
                          },
                          title: const Text('Attached bath per room', style: TextStyle(fontSize: 13)),
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const _SectionHeader('Common'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: CheckboxListTile(value: _mess, onChanged: (val) {setState(() => _mess = val ?? true); _save();}, title: const Text('Mess / dining', style: TextStyle(fontSize: 13)), contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading)),
                      Expanded(child: CheckboxListTile(value: _warden, onChanged: (val) {setState(() => _warden = val ?? true); _save();}, title: const Text('Warden room', style: TextStyle(fontSize: 13)), contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading)),
                      Expanded(child: CheckboxListTile(value: _commonHall, onChanged: (val) {setState(() => _commonHall = val ?? true); _save();}, title: const Text('Common hall', style: TextStyle(fontSize: 13)), contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading)),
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

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(fontSize: 13, letterSpacing: 0.6, color: AppTheme.textSecondary),
    );
  }
}
