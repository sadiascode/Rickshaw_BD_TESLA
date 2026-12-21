import 'dart:math';
import 'package:rickshaw_game/core/constants/dhaka_locations.dart';
import 'package:rickshaw_game/game/road/road_segment.dart';

class DhakaRouteInfo {
  final String startId;
  final String endId;
  final List<String> waypointsBn;
  const DhakaRouteInfo({
    required this.startId,
    required this.endId,
    required this.waypointsBn,
  });
}

class RoadNetwork {
  static const double segmentLength = 6.0; // meters per segment
  final List<RoadSegment> segments = [];
  final Random _rng = Random();

  static const Map<String, List<String>> _routeWaypointsBn = {
    'new_market->dhanmondi': ['নিউ মার্কেট', 'সাইন্স ল্যাব মোড়', 'ধানমন্ডি ২৭'],
    'farmgate->motijheel': ['ফার্মগেট', 'কারওয়ান বাজার', 'বাংলামোটর', 'মতিঝিল'],
    'mirpur->farmgate': ['মিরপুর ১০', 'মিরপুর ১ মোড়', 'আগারগাঁও', 'ফার্মগেট'],
    'old_dhaka->new_market': ['চকবাজার', 'বংশাল', 'নীলক্ষেত মোড়', 'নিউ মার্কেট'],
    'dhanmondi->farmgate': ['ধানমন্ডি ২৭', 'কলাবাগান', 'পান্থপথ', 'ফার্মগেট'],
  };

  List<String> getWaypointsBn(DhakaLocation from, DhakaLocation to) {
    final key = '${from.id}->${to.id}';
    return _routeWaypointsBn[key] ?? [from.nameBn, 'মাঝপথ মোড়', to.nameBn];
  }

  double _widthForLocation(String locationId) {
    switch (locationId) {
      case 'old_dhaka':
        return 0.74;
      case 'village':
        return 0.78;
      case 'new_market':
        return 0.92;
      case 'dhanmondi':
      case 'farmgate':
        return 1.05;
      case 'mirpur':
      case 'residential':
      case 'motijheel':
        return 1.20;
      default:
        return 1.0;
    }
  }

  void initForLocation(String locationId) {
    segments.clear();
    appendRouteSegments(
      startZ: 0.0,
      totalMeters: 900.0,
      fromLocationId: locationId,
      toLocationId: locationId,
      waypointsBn: [DhakaLocations.byId(locationId).nameBn],
    );
  }

  void appendRouteSegments({
    required double startZ,
    required double totalMeters,
    required String fromLocationId,
    required String toLocationId,
    required List<String> waypointsBn,
  }) {
    final count = (totalMeters / segmentLength).ceil().clamp(20, 400);
    final baseIdx = segments.length;

    // Build realistic alternating straight + curve + junction blocks
    int cursor = 0;
    while (cursor < count) {
      final blockLen = 8 + _rng.nextInt(14);
      final roll = _rng.nextDouble();
      double targetCurve = 0.0;
      if (roll < 0.34) {
        targetCurve = -0.35 - _rng.nextDouble() * 0.45; // Left bend
      } else if (roll < 0.68) {
        targetCurve = 0.35 + _rng.nextDouble() * 0.45; // Right bend
      }

      final elevRoll = _rng.nextDouble();
      final targetElev = elevRoll < 0.2
          ? 0.25
          : (elevRoll < 0.4 ? -0.2 : 0.0);

      for (var k = 0; k < blockLen && cursor < count; k++, cursor++) {
        final idx = baseIdx + cursor;
        final z0 = startZ + cursor * segmentLength;
        final z1 = z0 + segmentLength;
        final progress = cursor / count;
        final locId = progress < 0.55 ? fromLocationId : toLocationId;
        final wpIdx = (progress * waypointsBn.length)
            .floor()
            .clamp(0, waypointsBn.length - 1);

        // Smooth ease-in/out curvature
        final env = sin((k / blockLen) * pi);
        final curve = targetCurve * env;
        final elev = targetElev * env;

        // Place realistic intersections & crosswalks every ~18-26 segments
        var intersection = IntersectionType.none;
        var crosswalk = false;
        if (cursor > 4 && cursor % 22 == 0) {
          final types = [
            IntersectionType.fourWay,
            IntersectionType.leftBranch,
            IntersectionType.rightBranch,
            IntersectionType.roundabout,
          ];
          intersection = types[_rng.nextInt(types.length)];
          crosswalk = true;
        } else if (cursor > 4 && cursor % 15 == 0) {
          crosswalk = true;
        }

        // Occasional realistic Dhaka potholes/patches
        final pothole = _rng.nextDouble() < 0.12
            ? (_rng.nextDouble() * 1.4 - 0.7)
            : null;

        segments.add(
          RoadSegment(
            index: idx,
            zStart: z0,
            zEnd: z1,
            curvature: curve,
            elevation: elev,
            widthFactor: _widthForLocation(locId),
            intersection: intersection,
            hasCrosswalk: crosswalk,
            potholeLaneX: pothole,
            locationId: locId,
            subAreaBn: waypointsBn[wpIdx],
          ),
        );
      }
    }
  }

  RoadSegment segmentAt(double z) {
    if (segments.isEmpty) {
      return const RoadSegment(
        index: 0,
        zStart: 0,
        zEnd: 6,
        locationId: 'new_market',
      );
    }
    final firstZ = segments.first.zStart;
    final idx = ((z - firstZ) / segmentLength).floor().clamp(0, segments.length - 1);
    return segments[idx];
  }

  /// Drops segments at or beyond [fromZ] and lays the trip route there.
  ///
  /// The road is pre-filled far ahead of the player. Appending at the
  /// network's end would place waypoints past a short drop-off, so the
  /// ride would never enter them.
  void rebuildAhead({
    required double fromZ,
    required double totalMeters,
    required String fromLocationId,
    required String toLocationId,
    required List<String> waypointsBn,
  }) {
    segments.removeWhere((s) => s.zStart >= fromZ - 0.001);
    final startZ = segments.isEmpty ? fromZ : segments.last.zEnd;
    appendRouteSegments(
      startZ: startZ,
      totalMeters: totalMeters,
      fromLocationId: fromLocationId,
      toLocationId: toLocationId,
      waypointsBn: waypointsBn,
    );
  }

  void ensureAhead(double currentZ, String locationId) {
    if (segments.isEmpty) {
      initForLocation(locationId);
      return;
    }
    final lastZ = segments.last.zEnd;
    if (lastZ - currentZ < 240.0) {
      appendRouteSegments(
        startZ: lastZ,
        totalMeters: 420.0,
        fromLocationId: locationId,
        toLocationId: locationId,
        waypointsBn: [DhakaLocations.byId(locationId).nameBn],
      );
    }
    // Trim far behind segments to keep memory low
    while (segments.length > 350 && segments.first.zEnd < currentZ - 60.0) {
      segments.removeAt(0);
    }
  }
}
