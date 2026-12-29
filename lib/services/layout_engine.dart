import 'dart:math' as math;
import '../models/site_model.dart';
import '../models/building_model.dart';
import '../models/program_model.dart';
import '../models/bye_laws_model.dart';
import '../models/room_model.dart';

class PlacedRoom {
  final String name;
  final double x;
  final double y;
  final double width;
  final double depth;
  final bool needsPlumbing;

  PlacedRoom({
    required this.name,
    required this.x,
    required this.y,
    required this.width,
    required this.depth,
    this.needsPlumbing = false,
  });

  double get area => width * depth;
}

class LayoutResult {
  final List<PlacedRoom> rooms;
  final double buildingWidth;
  final double buildingDepth;
  final double plotWidth;
  final double plotDepth;
  final double frontSetback;
  final double rearSetback;
  final double sideSetback;
  final double plotArea;
  final double buildingFootprint;
  final double coveragePercent;
  final List<String> errors;
  final List<String> warnings;

  LayoutResult({
    required this.rooms,
    required this.buildingWidth,
    required this.buildingDepth,
    required this.plotWidth,
    required this.plotDepth,
    required this.frontSetback,
    required this.rearSetback,
    required this.sideSetback,
    required this.plotArea,
    required this.buildingFootprint,
    required this.coveragePercent,
    required this.errors,
    required this.warnings,
  });

  double get totalRoomArea => rooms.fold(0.0, (sum, r) => sum + r.area);
}

class LayoutEngine {
  static LayoutResult generate({
    required SiteModel site,
    required BuildingModel building,
    required ProgramModel program,
    required ByeLawsModel byeLaws,
  }) {
    final errors = <String>[];
    final warnings = <String>[];

    // Calculate setbacks
    final plotW = site.plotWidth;
    final plotD = site.plotDepth;
    final plotArea = site.plotArea;

    final frontSB = site.frontSetback ?? _getDefaultSetback(plotW, plotD, 'front');
    final rearSB = site.rearSetback ?? _getDefaultSetback(plotW, plotD, 'rear');
    final sideSB = site.sideSetback ?? _getDefaultSetback(plotW, plotD, 'side');

    if (site.frontSetback == null || site.rearSetback == null || site.sideSetback == null) {
      warnings.add('Setback values blank — generic defaults used. Verify with your city bye-laws.');
    }

    final buildingW = plotW - (2 * sideSB);
    final buildingD = plotD - frontSB - rearSB;

    if (buildingW <= 0 || buildingD <= 0) {
      errors.add('Setbacks exceed plot size — building area is zero.');
      return LayoutResult(
        rooms: [],
        buildingWidth: buildingW,
        buildingDepth: buildingD,
        plotWidth: plotW,
        plotDepth: plotD,
        frontSetback: frontSB,
        rearSetback: rearSB,
        sideSetback: sideSB,
        plotArea: plotArea,
        buildingFootprint: 0,
        coveragePercent: 0,
        errors: errors,
        warnings: warnings,
      );
    }

    // Generate room list from program
    final roomsToPlace = <RoomModel>[];

    for (final room in program.rooms) {
      for (int i = 0; i < room.count; i++) {
        roomsToPlace.add(room);
      }
    }

    if (roomsToPlace.isEmpty) {
      warnings.add('No rooms in program. Add rooms to generate layout.');
    }

    // Simple guillotine packing algorithm
    final placedRooms = <PlacedRoom>[];
    double currentX = 0;
    double currentY = 0;
    double rowMaxDepth = 0;

    // Sort: plumbing rooms first (back-to-back), then by area descending
    roomsToPlace.sort((a, b) {
      if (a.needsPlumbing != b.needsPlumbing) {
        return a.needsPlumbing ? -1 : 1;
      }
      return (b.width * b.depth).compareTo(a.width * a.depth);
    });

    for (final room in roomsToPlace) {
      // Try to fit in current row
      if (currentX + room.width > buildingW + 0.1) {
        // Move to next row
        currentY += rowMaxDepth;
        currentX = 0;
        rowMaxDepth = 0;
      }

      // Check if still fits in building depth
      if (currentY + room.depth > buildingD + 0.1) {
        warnings.add('${room.name} could not fit — building area exceeded. Consider larger plot or fewer rooms.');
        continue;
      }

      placedRooms.add(PlacedRoom(
        name: room.name,
        x: currentX,
        y: currentY,
        width: room.width,
        depth: room.depth,
        needsPlumbing: room.needsPlumbing,
      ));

      currentX += room.width;
      rowMaxDepth = math.max(rowMaxDepth, room.depth);
    }

    // Calculate coverage
    final footprint = buildingW * buildingD;
    final coveragePct = (footprint / plotArea) * 100;

    // Validations
    if (byeLaws.groundCoverage != null && coveragePct > byeLaws.groundCoverage!) {
      errors.add(
        'Ground coverage ${coveragePct.toStringAsFixed(1)}% exceeds limit ${byeLaws.groundCoverage!.toStringAsFixed(1)}%',
      );
    } else if (byeLaws.groundCoverage == null) {
      warnings.add('Ground coverage limit not set — using generic NBC defaults.');
    }

    // Check room sizes
    for (final room in placedRooms) {
      if (room.needsPlumbing && (room.width < 4 || room.depth < 4)) {
        errors.add('${room.name} too small (${room.width.toStringAsFixed(1)} × ${room.depth.toStringAsFixed(1)} ft) — minimum 4 ft for plumbing.');
      }

      // NBC min habitable room area ~102 sqft (9.5 m²)
      if (!room.needsPlumbing &&
          !room.name.toLowerCase().contains('bath') &&
          !room.name.toLowerCase().contains('toilet') &&
          !room.name.toLowerCase().contains('balcony') &&
          !room.name.toLowerCase().contains('sit-out') &&
          !room.name.toLowerCase().contains('store') &&
          room.area < 100) {
        warnings.add('${room.name} area ${room.area.toStringAsFixed(0)} sqft — NBC minimum ~102 sqft for habitable rooms.');
      }
    }

    return LayoutResult(
      rooms: placedRooms,
      buildingWidth: buildingW,
      buildingDepth: buildingD,
      plotWidth: plotW,
      plotDepth: plotD,
      frontSetback: frontSB,
      rearSetback: rearSB,
      sideSetback: sideSB,
      plotArea: plotArea,
      buildingFootprint: footprint,
      coveragePercent: coveragePct,
      errors: errors,
      warnings: warnings,
    );
  }

  static double _getDefaultSetback(double width, double depth, String type) {
    // Generic defaults (to be verified with NBC 2016)
    switch (type) {
      case 'front':
        return math.max(3, width * 0.1);
      case 'rear':
        return math.max(3, depth * 0.1);
      case 'side':
        return math.max(3, width * 0.08);
      default:
        return 3;
    }
  }
}
