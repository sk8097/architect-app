import 'room_model.dart';

class ProgramModel {
  List<RoomModel> rooms;

  // Apartment specific
  int? unit1RK;
  int? unit1BHK;
  int? unit2BHK;
  int? unit3BHK;

  // Hostel specific
  int? hostelRooms;
  int? bedsPerRoom;
  double? hostelRoomWidth;
  double? hostelRoomDepth;
  bool? attachedBathPerRoom;
  bool? messHall;
  bool? wardenRoom;
  bool? commonHall;

  ProgramModel({
    List<RoomModel>? rooms,
    this.unit1RK,
    this.unit1BHK,
    this.unit2BHK,
    this.unit3BHK,
    this.hostelRooms,
    this.bedsPerRoom,
    this.hostelRoomWidth,
    this.hostelRoomDepth,
    this.attachedBathPerRoom,
    this.messHall,
    this.wardenRoom,
    this.commonHall,
  }) : rooms = rooms ?? [];

  Map<String, dynamic> toJson() => {
        'rooms': rooms.map((r) => r.toJson()).toList(),
        'unit1RK': unit1RK,
        'unit1BHK': unit1BHK,
        'unit2BHK': unit2BHK,
        'unit3BHK': unit3BHK,
        'hostelRooms': hostelRooms,
        'bedsPerRoom': bedsPerRoom,
        'hostelRoomWidth': hostelRoomWidth,
        'hostelRoomDepth': hostelRoomDepth,
        'attachedBathPerRoom': attachedBathPerRoom,
        'messHall': messHall,
        'wardenRoom': wardenRoom,
        'commonHall': commonHall,
      };

  factory ProgramModel.fromJson(Map<String, dynamic> json) => ProgramModel(
        rooms: (json['rooms'] as List?)
                ?.map((r) => RoomModel.fromJson(r))
                .toList() ??
            [],
        unit1RK: json['unit1RK'],
        unit1BHK: json['unit1BHK'],
        unit2BHK: json['unit2BHK'],
        unit3BHK: json['unit3BHK'],
        hostelRooms: json['hostelRooms'],
        bedsPerRoom: json['bedsPerRoom'],
        hostelRoomWidth: json['hostelRoomWidth']?.toDouble(),
        hostelRoomDepth: json['hostelRoomDepth']?.toDouble(),
        attachedBathPerRoom: json['attachedBathPerRoom'],
        messHall: json['messHall'],
        wardenRoom: json['wardenRoom'],
        commonHall: json['commonHall'],
      );
}
