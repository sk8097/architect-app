class BuildingModel {
  String structureType; // rcc, load-bearing
  String floors; // G, G+1, G+2, G+3, G+4, G+5
  double floorHeight;
  double plinthHeight;
  String staircaseType; // dog-legged, straight, open-well
  double staircaseWidth;
  String? staircasePosition; // auto, left, right, center
  String liftType; // none, 6, 8, 13
  int carParking;
  int bikeParking;
  String parkingType; // covered, open
  bool terraceMumty;
  bool basement;

  BuildingModel({
    this.structureType = 'rcc',
    this.floors = 'G',
    this.floorHeight = 10,
    this.plinthHeight = 1.5,
    this.staircaseType = 'dog-legged',
    this.staircaseWidth = 3,
    this.staircasePosition = 'auto',
    this.liftType = 'none',
    this.carParking = 1,
    this.bikeParking = 2,
    this.parkingType = 'covered',
    this.terraceMumty = true,
    this.basement = false,
  });

  int get totalFloors {
    if (floors == 'G') return 1;
    final parts = floors.split('+');
    if (parts.length == 2) {
      return 1 + (int.tryParse(parts[1]) ?? 0);
    }
    return 1;
  }

  bool get needsLift {
    // Auto-enable lift from G+3 (NBC guideline)
    return totalFloors > 3 || liftType != 'none';
  }

  Map<String, dynamic> toJson() => {
        'structureType': structureType,
        'floors': floors,
        'floorHeight': floorHeight,
        'plinthHeight': plinthHeight,
        'staircaseType': staircaseType,
        'staircaseWidth': staircaseWidth,
        'staircasePosition': staircasePosition,
        'liftType': liftType,
        'carParking': carParking,
        'bikeParking': bikeParking,
        'parkingType': parkingType,
        'terraceMumty': terraceMumty,
        'basement': basement,
      };

  factory BuildingModel.fromJson(Map<String, dynamic> json) => BuildingModel(
        structureType: json['structureType'] ?? 'rcc',
        floors: json['floors'] ?? 'G',
        floorHeight: (json['floorHeight'] ?? 10).toDouble(),
        plinthHeight: (json['plinthHeight'] ?? 1.5).toDouble(),
        staircaseType: json['staircaseType'] ?? 'dog-legged',
        staircaseWidth: (json['staircaseWidth'] ?? 3).toDouble(),
        staircasePosition: json['staircasePosition'] ?? 'auto',
        liftType: json['liftType'] ?? 'none',
        carParking: json['carParking'] ?? 1,
        bikeParking: json['bikeParking'] ?? 2,
        parkingType: json['parkingType'] ?? 'covered',
        terraceMumty: json['terraceMumty'] ?? true,
        basement: json['basement'] ?? false,
      );
}
