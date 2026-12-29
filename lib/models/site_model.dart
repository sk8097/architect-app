class SiteModel {
  double plotWidth;
  double plotDepth;
  String plotShape; // rect, corner, L
  String roadSide; // N, S, E, W
  double roadWidth;
  String facing;
  double northAngle;
  String? lShapeCutDims; // "W×D" for L-shape
  String? cornerSecondRoadSide;
  double? cornerSecondRoadWidth;
  bool vastuEnabled;

  // Setbacks (user input, optional)
  double? frontSetback;
  double? rearSetback;
  double? sideSetback;

  SiteModel({
    this.plotWidth = 30,
    this.plotDepth = 40,
    this.plotShape = 'rect',
    this.roadSide = 'E',
    this.roadWidth = 30,
    this.facing = 'E',
    this.northAngle = 0,
    this.lShapeCutDims,
    this.cornerSecondRoadSide,
    this.cornerSecondRoadWidth,
    this.vastuEnabled = false,
    this.frontSetback,
    this.rearSetback,
    this.sideSetback,
  });

  double get plotArea {
    if (plotShape == 'L' && lShapeCutDims != null) {
      final parts = lShapeCutDims!.split('×');
      if (parts.length == 2) {
        final cutW = double.tryParse(parts[0].trim()) ?? 0;
        final cutD = double.tryParse(parts[1].trim()) ?? 0;
        return (plotWidth * plotDepth) - (cutW * cutD);
      }
    }
    return plotWidth * plotDepth;
  }

  Map<String, dynamic> toJson() => {
        'plotWidth': plotWidth,
        'plotDepth': plotDepth,
        'plotShape': plotShape,
        'roadSide': roadSide,
        'roadWidth': roadWidth,
        'facing': facing,
        'northAngle': northAngle,
        'lShapeCutDims': lShapeCutDims,
        'cornerSecondRoadSide': cornerSecondRoadSide,
        'cornerSecondRoadWidth': cornerSecondRoadWidth,
        'vastuEnabled': vastuEnabled,
        'frontSetback': frontSetback,
        'rearSetback': rearSetback,
        'sideSetback': sideSetback,
      };

  factory SiteModel.fromJson(Map<String, dynamic> json) => SiteModel(
        plotWidth: (json['plotWidth'] ?? 30).toDouble(),
        plotDepth: (json['plotDepth'] ?? 40).toDouble(),
        plotShape: json['plotShape'] ?? 'rect',
        roadSide: json['roadSide'] ?? 'E',
        roadWidth: (json['roadWidth'] ?? 30).toDouble(),
        facing: json['facing'] ?? 'E',
        northAngle: (json['northAngle'] ?? 0).toDouble(),
        lShapeCutDims: json['lShapeCutDims'],
        cornerSecondRoadSide: json['cornerSecondRoadSide'],
        cornerSecondRoadWidth: json['cornerSecondRoadWidth']?.toDouble(),
        vastuEnabled: json['vastuEnabled'] ?? false,
        frontSetback: json['frontSetback']?.toDouble(),
        rearSetback: json['rearSetback']?.toDouble(),
        sideSetback: json['sideSetback']?.toDouble(),
      );
}
