class RoomModel {
  String name;
  int count;
  double width;
  double depth;
  bool needsPlumbing;
  bool needsWindow;
  bool attachedToilet;
  bool wardrobe;

  RoomModel({
    required this.name,
    this.count = 1,
    required this.width,
    required this.depth,
    this.needsPlumbing = false,
    this.needsWindow = true,
    this.attachedToilet = false,
    this.wardrobe = false,
  });

  double get area => width * depth;

  Map<String, dynamic> toJson() => {
        'name': name,
        'count': count,
        'width': width,
        'depth': depth,
        'needsPlumbing': needsPlumbing,
        'needsWindow': needsWindow,
        'attachedToilet': attachedToilet,
        'wardrobe': wardrobe,
      };

  factory RoomModel.fromJson(Map<String, dynamic> json) => RoomModel(
        name: json['name'] ?? '',
        count: json['count'] ?? 1,
        width: (json['width'] ?? 10).toDouble(),
        depth: (json['depth'] ?? 10).toDouble(),
        needsPlumbing: json['needsPlumbing'] ?? false,
        needsWindow: json['needsWindow'] ?? true,
        attachedToilet: json['attachedToilet'] ?? false,
        wardrobe: json['wardrobe'] ?? false,
      );

  RoomModel copyWith({
    String? name,
    int? count,
    double? width,
    double? depth,
    bool? needsPlumbing,
    bool? needsWindow,
    bool? attachedToilet,
    bool? wardrobe,
  }) =>
      RoomModel(
        name: name ?? this.name,
        count: count ?? this.count,
        width: width ?? this.width,
        depth: depth ?? this.depth,
        needsPlumbing: needsPlumbing ?? this.needsPlumbing,
        needsWindow: needsWindow ?? this.needsWindow,
        attachedToilet: attachedToilet ?? this.attachedToilet,
        wardrobe: wardrobe ?? this.wardrobe,
      );
}
