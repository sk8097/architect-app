import '../models/plan_models/plan_model.dart';
import '../models/site_model.dart';
import '../models/building_model.dart';
import '../models/program_model.dart';
import '../models/bye_laws_model.dart';
import 'dart:math' as math;

/// Advanced layout engine with proper architectural elements
class AdvancedLayoutEngine {
  static PlanModel generate({
    required SiteModel site,
    required BuildingModel building,
    required ProgramModel program,
    required ByeLawsModel byeLaws,
    required String projectName,
    required int bhk,
  }) {
    // Convert feet to mm (1 ft = 304.8 mm)
    final plotWidthMm = site.plotWidth * 304.8;
    final plotDepthMm = site.plotDepth * 304.8;

    // Calculate setbacks in mm
    final frontSBMm = (site.frontSetback ?? _defaultSetback(site.plotWidth)) * 304.8;
    final rearSBMm = (site.rearSetback ?? _defaultSetback(site.plotDepth)) * 304.8;
    final sideSBMm = (site.sideSetback ?? _defaultSetback(site.plotWidth) * 0.8) * 304.8;

    final buildingWidthMm = plotWidthMm - (2 * sideSBMm);
    final buildingDepthMm = plotDepthMm - frontSBMm - rearSBMm;

    // Wall thickness
    const outerWallThickness = 230.0; // 9 inches = 230mm
    const innerWallThickness = 115.0; // 4.5 inches = 115mm

    // Generate walls
    final walls = <WallModel>[];
    final rooms = <RoomPlanModel>[];
    final doors = <DoorModel>[];
    final windows = <WindowModel>[];
    final furniture = <FurnitureModel>[];

    // Outer walls
    walls.addAll([
      WallModel(
        id: 'OUTER_WEST',
        rect: [sideSBMm, frontSBMm, sideSBMm + outerWallThickness, frontSBMm + buildingDepthMm],
        kind: 'outer',
      ),
      WallModel(
        id: 'OUTER_EAST',
        rect: [
          sideSBMm + buildingWidthMm - outerWallThickness,
          frontSBMm,
          sideSBMm + buildingWidthMm,
          frontSBMm + buildingDepthMm
        ],
        kind: 'outer',
      ),
      WallModel(
        id: 'OUTER_NORTH',
        rect: [
          sideSBMm,
          frontSBMm + buildingDepthMm - outerWallThickness,
          sideSBMm + buildingWidthMm,
          frontSBMm + buildingDepthMm
        ],
        kind: 'outer',
      ),
      WallModel(
        id: 'OUTER_SOUTH',
        rect: [sideSBMm, frontSBMm, sideSBMm + buildingWidthMm, frontSBMm + outerWallThickness],
        kind: 'outer',
      ),
    ]);

    // Calculate clear internal dimensions
    final internalWidth = buildingWidthMm - (2 * outerWallThickness);
    final internalDepth = buildingDepthMm - (2 * outerWallThickness);
    final baseX = sideSBMm + outerWallThickness;
    final baseY = frontSBMm + outerWallThickness;

    // Generate rooms based on program
    double currentY = baseY;
    final roomsToPlace = program.rooms.where((r) => r.count > 0).toList();

    // Sort rooms: living/dining first, then bedrooms, then services
    roomsToPlace.sort((a, b) {
      final priorityA = _getRoomPriority(a.name);
      final priorityB = _getRoomPriority(b.name);
      return priorityA.compareTo(priorityB);
    });

    int roomIndex = 0;
    for (final roomSpec in roomsToPlace) {
      for (int i = 0; i < roomSpec.count; i++) {
        final roomWidthMm = roomSpec.width * 304.8;
        final roomDepthMm = roomSpec.depth * 304.8;

        // Check if room fits
        if (currentY + roomDepthMm > baseY + internalDepth) break;

        final roomId = 'ROOM_${roomIndex + 1}';
        final x1 = baseX;
        final y1 = currentY;
        final x2 = baseX + math.min(roomWidthMm, internalWidth);
        final y2 = currentY + roomDepthMm;

        rooms.add(RoomPlanModel(
          id: roomId,
          label: roomSpec.name,
          clearBounds: [x1, y1, x2, y2],
          expectedDimensions: {
            'width': roomWidthMm,
            'depth': roomDepthMm,
          },
          textXY: [(x1 + x2) / 2, (y1 + y2) / 2],
        ));

        // Add internal wall below room (if not last room)
        if (roomIndex < roomsToPlace.fold(0, (sum, r) => sum + r.count) - 1) {
          walls.add(WallModel(
            id: 'WALL_H_$roomIndex',
            rect: [baseX, y2, baseX + internalWidth, y2 + innerWallThickness],
            kind: 'inner',
          ));
        }

        // Add door for room
        if (!roomSpec.name.toLowerCase().contains('balcony') &&
            !roomSpec.name.toLowerCase().contains('sit-out')) {
          final doorWidth = 900.0; // 900mm standard door
          final doorHingeX = x1 + (x2 - x1) / 2 - doorWidth / 2;
          final doorHingeY = y1;

          doors.add(DoorModel(
            id: 'DOOR_$roomIndex',
            wallId: roomIndex == 0 ? 'OUTER_SOUTH' : 'WALL_H_${roomIndex - 1}',
            hingeXY: [doorHingeX, doorHingeY],
            width: doorWidth,
            orientation: 'horizontal',
            openingInterval: [doorHingeX, doorHingeX + doorWidth],
          ));
        }

        // Add window if needed
        if (roomSpec.needsWindow) {
          final windowWidth = 1200.0; // 1200mm standard window
          final windowCenterX = x1 + (x2 - x1) / 2;
          final windowStart = windowCenterX - windowWidth / 2;

          windows.add(WindowModel(
            id: 'WIN_$roomIndex',
            wallId: 'OUTER_WEST',
            absoluteInterval: [y1 + 500, y2 - 500],
          ));
        }

        // Add furniture
        _addFurniture(furniture, roomSpec.name, x1, y1, x2, y2);

        currentY = y2 + innerWallThickness;
        roomIndex++;
      }
    }

    return PlanModel(
      project: ProjectInfo(
        name: projectName,
        plotLabel: '${site.plotWidth.toStringAsFixed(0)}x${site.plotDepth.toStringAsFixed(0)} ft',
        facing: site.facing,
        bhk: bhk,
        floors: building.floors,
      ),
      plot: PlotInfo(
        width: plotWidthMm,
        depth: plotDepthMm,
      ),
      render: RenderConfig(),
      walls: walls,
      rooms: rooms,
      doors: doors,
      windows: windows,
      furniture: furniture,
    );
  }

  static int _getRoomPriority(String roomName) {
    final lower = roomName.toLowerCase();
    if (lower.contains('living')) return 1;
    if (lower.contains('dining')) return 2;
    if (lower.contains('kitchen')) return 3;
    if (lower.contains('bedroom') || lower.contains('master')) return 4;
    if (lower.contains('bath') || lower.contains('toilet')) return 5;
    return 6;
  }

  static void _addFurniture(
      List<FurnitureModel> furniture, String roomName, double x1, double y1, double x2, double y2) {
    final lower = roomName.toLowerCase();
    final roomWidth = x2 - x1;
    final roomDepth = y2 - y1;

    if (lower.contains('bedroom') || lower.contains('master')) {
      // Add bed
      final bedWidth = 1800.0; // 6 ft
      final bedDepth = 2000.0; // 6.5 ft
      furniture.add(FurnitureModel(
        type: 'BED',
        bounds: [
          x1 + (roomWidth - bedWidth) / 2,
          y2 - bedDepth - 300,
          x1 + (roomWidth - bedWidth) / 2 + bedWidth,
          y2 - 300,
        ],
      ));

      // Add wardrobe
      furniture.add(FurnitureModel(
        type: 'WARDROBE',
        bounds: [x1 + 200, y1 + 200, x1 + 800, y1 + 800],
      ));
    } else if (lower.contains('living')) {
      // Add sofa
      furniture.add(FurnitureModel(
        type: 'SOFA',
        bounds: [x1 + 300, y1 + roomDepth / 2 - 400, x2 - 300, y1 + roomDepth / 2 + 400],
      ));
    } else if (lower.contains('dining')) {
      // Add dining table
      furniture.add(FurnitureModel(
        type: 'DINING_TABLE',
        bounds: [
          x1 + (roomWidth - 1500) / 2,
          y1 + (roomDepth - 1000) / 2,
          x1 + (roomWidth - 1500) / 2 + 1500,
          y1 + (roomDepth - 1000) / 2 + 1000,
        ],
      ));
    } else if (lower.contains('bath') || lower.contains('toilet')) {
      // Add WC
      furniture.add(FurnitureModel(
        type: 'WC',
        bounds: [x1 + 300, y1 + 300, x1 + 900, y1 + 1100],
      ));

      // Add basin
      furniture.add(FurnitureModel(
        type: 'BASIN',
        bounds: [x2 - 900, y1 + 300, x2 - 300, y1 + 900],
      ));
    }
  }

  static double _defaultSetback(double dimension) {
    return math.max(3, dimension * 0.1);
  }
}
