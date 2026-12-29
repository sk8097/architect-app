class ByeLawsModel {
  double? groundCoverage; // percentage
  double? far;
  double? maxHeight;
  double? parkingECS;

  ByeLawsModel({
    this.groundCoverage,
    this.far,
    this.maxHeight,
    this.parkingECS,
  });

  // Generic defaults (NBC 2016 approximations - to be verified)
  static ByeLawsModel getGenericDefaults(String subCategory, double plotArea) {
    // These are PLACEHOLDER values - actual NBC 2016 verification needed
    double gc = 60; // Generic 60% for most residential
    double farVal = 150; // Generic FAR 1.5
    double mh = 40; // Generic max height 40 ft

    if (plotArea > 10000) {
      gc = 45; // Larger plots usually have lower coverage
      farVal = 180;
    }

    return ByeLawsModel(
      groundCoverage: gc,
      far: farVal,
      maxHeight: mh,
      parkingECS: _getDefaultParkingECS(subCategory),
    );
  }

  static double _getDefaultParkingECS(String subCategory) {
    switch (subCategory) {
      case '1RK':
      case '1BHK':
        return 1;
      case '2BHK':
      case 'Row House':
        return 2;
      case '3BHK':
      case 'Duplex':
        return 2;
      case '4BHK+':
      case 'Villa / Bungalow':
        return 3;
      case 'Farmhouse':
        return 2;
      case 'Apartment Building':
        return 8; // Will vary by unit count
      case 'Hostel / PG':
        return 4; // Will vary by bed count
      default:
        return 2;
    }
  }

  Map<String, dynamic> toJson() => {
        'groundCoverage': groundCoverage,
        'far': far,
        'maxHeight': maxHeight,
        'parkingECS': parkingECS,
      };

  factory ByeLawsModel.fromJson(Map<String, dynamic> json) => ByeLawsModel(
        groundCoverage: json['groundCoverage']?.toDouble(),
        far: json['far']?.toDouble(),
        maxHeight: json['maxHeight']?.toDouble(),
        parkingECS: json['parkingECS']?.toDouble(),
      );
}
