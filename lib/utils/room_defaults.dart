import '../models/room_model.dart';

class RoomDefaults {
  static const Map<String, List<Map<String, dynamic>>> defaults = {
    '1RK': [
      {'name': 'Living/Bed', 'count': 1, 'w': 14.0, 'd': 12.0, 'plumb': false},
      {'name': 'Kitchenette', 'count': 1, 'w': 7.0, 'd': 6.0, 'plumb': true},
      {'name': 'Bath', 'count': 1, 'w': 4.0, 'd': 7.0, 'plumb': true},
      {'name': 'Sit-out', 'count': 1, 'w': 10.0, 'd': 5.0, 'plumb': false},
    ],
    '1BHK': [
      {'name': 'Living', 'count': 1, 'w': 12.0, 'd': 14.0, 'plumb': false},
      {'name': 'Kitchen', 'count': 1, 'w': 8.0, 'd': 10.0, 'plumb': true},
      {'name': 'Bedroom', 'count': 1, 'w': 10.0, 'd': 12.0, 'plumb': false},
      {'name': 'Bath', 'count': 1, 'w': 4.0, 'd': 7.0, 'plumb': true},
      {'name': 'Sit-out', 'count': 1, 'w': 10.0, 'd': 5.0, 'plumb': false},
    ],
    '2BHK': [
      {'name': 'Living', 'count': 1, 'w': 12.0, 'd': 15.0, 'plumb': false},
      {'name': 'Dining', 'count': 1, 'w': 10.0, 'd': 11.0, 'plumb': false},
      {'name': 'Kitchen', 'count': 1, 'w': 8.0, 'd': 10.0, 'plumb': true},
      {'name': 'Master Bedroom', 'count': 1, 'w': 12.0, 'd': 13.0, 'plumb': false},
      {'name': 'Bedroom 2', 'count': 1, 'w': 10.0, 'd': 12.0, 'plumb': false},
      {'name': 'Bath (master)', 'count': 1, 'w': 4.0, 'd': 7.0, 'plumb': true},
      {'name': 'Bath (common)', 'count': 1, 'w': 4.0, 'd': 6.0, 'plumb': true},
      {'name': 'Balcony', 'count': 1, 'w': 10.0, 'd': 4.0, 'plumb': false},
    ],
    '3BHK': [
      {'name': 'Living', 'count': 1, 'w': 13.0, 'd': 16.0, 'plumb': false},
      {'name': 'Dining', 'count': 1, 'w': 10.0, 'd': 12.0, 'plumb': false},
      {'name': 'Kitchen', 'count': 1, 'w': 9.0, 'd': 11.0, 'plumb': true},
      {'name': 'Master Bedroom', 'count': 1, 'w': 12.0, 'd': 14.0, 'plumb': false},
      {'name': 'Bedroom 2', 'count': 1, 'w': 11.0, 'd': 12.0, 'plumb': false},
      {'name': 'Bedroom 3', 'count': 1, 'w': 10.0, 'd': 12.0, 'plumb': false},
      {'name': 'Bath (master)', 'count': 1, 'w': 4.0, 'd': 7.0, 'plumb': true},
      {'name': 'Bath 2', 'count': 1, 'w': 4.0, 'd': 7.0, 'plumb': true},
      {'name': 'Bath (common)', 'count': 1, 'w': 4.0, 'd': 6.0, 'plumb': true},
      {'name': 'Pooja', 'count': 1, 'w': 5.0, 'd': 5.0, 'plumb': false},
      {'name': 'Balcony', 'count': 1, 'w': 10.0, 'd': 4.0, 'plumb': false},
    ],
    '4BHK+': [
      {'name': 'Living', 'count': 1, 'w': 14.0, 'd': 18.0, 'plumb': false},
      {'name': 'Dining', 'count': 1, 'w': 12.0, 'd': 14.0, 'plumb': false},
      {'name': 'Kitchen', 'count': 1, 'w': 10.0, 'd': 12.0, 'plumb': true},
      {'name': 'Master Bedroom', 'count': 1, 'w': 13.0, 'd': 15.0, 'plumb': false},
      {'name': 'Bedroom 2', 'count': 1, 'w': 11.0, 'd': 12.0, 'plumb': false},
      {'name': 'Bedroom 3', 'count': 1, 'w': 11.0, 'd': 12.0, 'plumb': false},
      {'name': 'Bedroom 4', 'count': 1, 'w': 10.0, 'd': 12.0, 'plumb': false},
      {'name': 'Bath (master)', 'count': 1, 'w': 4.0, 'd': 7.0, 'plumb': true},
      {'name': 'Bath 2', 'count': 1, 'w': 4.0, 'd': 7.0, 'plumb': true},
      {'name': 'Bath 3', 'count': 1, 'w': 4.0, 'd': 7.0, 'plumb': true},
      {'name': 'Bath (common)', 'count': 1, 'w': 4.0, 'd': 6.0, 'plumb': true},
      {'name': 'Pooja', 'count': 1, 'w': 5.0, 'd': 6.0, 'plumb': false},
      {'name': 'Store', 'count': 1, 'w': 4.0, 'd': 6.0, 'plumb': false},
      {'name': 'Balcony', 'count': 1, 'w': 12.0, 'd': 4.0, 'plumb': false},
    ],
  };

  static List<RoomModel> getRoomsForSubCategory(String subCategory) {
    // Use 3BHK defaults for Duplex, Row House, Villa, Farmhouse
    final key = ['Duplex', 'Row House', 'Villa / Bungalow', 'Farmhouse']
            .contains(subCategory)
        ? '3BHK'
        : subCategory;

    final roomData = defaults[key] ?? defaults['3BHK']!;

    return roomData
        .map((r) => RoomModel(
              name: r['name'] as String,
              count: r['count'] as int,
              width: r['w'] as double,
              depth: r['d'] as double,
              needsPlumbing: r['plumb'] as bool,
              needsWindow: !r['name'].toString().toLowerCase().contains('bath'),
            ))
        .toList();
  }

  static const List<Map<String, String>> subCategories = [
    {'id': '1RK', 'desc': 'Single room + kitchenette'},
    {'id': '1BHK', 'desc': '1 bedroom, hall, kitchen'},
    {'id': '2BHK', 'desc': '2 bedrooms, hall, kitchen'},
    {'id': '3BHK', 'desc': '3 bedrooms, hall, kitchen'},
    {'id': '4BHK+', 'desc': '4 or more bedrooms'},
    {'id': 'Duplex', 'desc': 'Ground + upper floor'},
    {'id': 'Row House', 'desc': 'Shared side wall'},
    {'id': 'Villa / Bungalow', 'desc': 'Independent house'},
    {'id': 'Farmhouse', 'desc': 'With large sit-out'},
    {'id': 'Apartment Building', 'desc': 'G+n floors, unit mix'},
    {'id': 'Hostel / PG', 'desc': 'Rooms + beds + mess'},
  ];
}
