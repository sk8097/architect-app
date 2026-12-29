class PlanModel {
  final String schemaVersion;
  final String generatorVersion;
  final String documentType;
  final ProjectInfo project;
  final PlotInfo plot;
  final RenderConfig render;
  final List<WallModel> walls;
  final List<RoomPlanModel> rooms;
  final List<DoorModel> doors;
  final List<WindowModel> windows;
  final List<FurnitureModel> furniture;

  PlanModel({
    this.schemaVersion = '1.0.0',
    this.generatorVersion = 'architect-app-v1.0',
    this.documentType = 'architectural_floor_plan',
    required this.project,
    required this.plot,
    required this.render,
    required this.walls,
    required this.rooms,
    this.doors = const [],
    this.windows = const [],
    this.furniture = const [],
  });

  Map<String, dynamic> toJson() => {
        'schema_version': schemaVersion,
        'generator_version': generatorVersion,
        'document_type': documentType,
        'project': project.toJson(),
        'plot': plot.toJson(),
        'render': render.toJson(),
        'walls': walls.map((w) => w.toJson()).toList(),
        'rooms': rooms.map((r) => r.toJson()).toList(),
        'openings': {
          'doors': doors.map((d) => d.toJson()).toList(),
          'windows': windows.map((w) => w.toJson()).toList(),
        },
        'furniture': furniture.map((f) => f.toJson()).toList(),
      };
}

class ProjectInfo {
  final String name;
  final String plotLabel;
  final String facing;
  final int bhk;
  final String floors;
  final String branding;

  ProjectInfo({
    required this.name,
    required this.plotLabel,
    required this.facing,
    required this.bhk,
    this.floors = 'G',
    this.branding = 'Architect App',
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'plot_label': plotLabel,
        'facing': facing,
        'bhk': bhk,
        'floors': floors,
        'branding': branding,
      };
}

class PlotInfo {
  final double width;  // in mm
  final double depth;  // in mm
  final String origin;
  final String northDirection;

  PlotInfo({
    required this.width,
    required this.depth,
    this.origin = 'SW',
    this.northDirection = 'UP',
  });

  Map<String, dynamic> toJson() => {
        'width': width,
        'depth': depth,
        'origin': origin,
        'north_direction': northDirection,
      };
}

class RenderConfig {
  final int pixelsPerMeter;
  final double paddingMm;
  final String wallColor;
  final String backgroundColor;
  final String furnitureColor;
  final String accentColor;

  RenderConfig({
    this.pixelsPerMeter = 130,
    this.paddingMm = 1000,
    this.wallColor = '#111827',
    this.backgroundColor = '#fffdf7',
    this.furnitureColor = '#dce9f5',
    this.accentColor = '#c99b2e',
  });

  Map<String, dynamic> toJson() => {
        'pixels_per_meter': pixelsPerMeter,
        'padding_mm': paddingMm,
        'wall_color': wallColor,
        'background_color': backgroundColor,
        'furniture_color': furnitureColor,
        'accent_color': accentColor,
      };
}

class WallModel {
  final String id;
  final List<double> rect; // [x1, y1, x2, y2] in mm
  final String kind;

  WallModel({
    required this.id,
    required this.rect,
    this.kind = 'outer',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'rect': rect,
        'kind': kind,
      };
}

class RoomPlanModel {
  final String id;
  final String label;
  final List<double> clearBounds; // [x1, y1, x2, y2] in mm
  final Map<String, double>? expectedDimensions;
  final List<double>? textXY;

  RoomPlanModel({
    required this.id,
    required this.label,
    required this.clearBounds,
    this.expectedDimensions,
    this.textXY,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'clear_bounds': clearBounds,
        if (expectedDimensions != null) 'expected_dimensions': expectedDimensions,
        if (textXY != null) 'text_xy': textXY,
      };
}

class DoorModel {
  final String id;
  final String wallId;
  final List<double> hingeXY;
  final double width;
  final String orientation;
  final List<double> openingInterval;

  DoorModel({
    required this.id,
    required this.wallId,
    required this.hingeXY,
    required this.width,
    required this.orientation,
    required this.openingInterval,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'wall_id': wallId,
        'hinge_xy': hingeXY,
        'width': width,
        'orientation': orientation,
        'opening_interval': openingInterval,
      };
}

class WindowModel {
  final String id;
  final String wallId;
  final List<double> absoluteInterval;

  WindowModel({
    required this.id,
    required this.wallId,
    required this.absoluteInterval,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'wall_id': wallId,
        'absolute_interval': absoluteInterval,
      };
}

class FurnitureModel {
  final String type;
  final List<double>? bounds; // [x1, y1, x2, y2] in mm

  FurnitureModel({
    required this.type,
    this.bounds,
  });

  Map<String, dynamic> toJson() => {
        'type': type,
        if (bounds != null) 'bounds': bounds,
      };
}
