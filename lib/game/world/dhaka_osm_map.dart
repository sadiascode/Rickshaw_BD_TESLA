import 'dart:math';
import 'package:vector_math/vector_math_64.dart';

class OsmRoadNode {
  final String id;
  final String nameBn;
  final double lat;
  final double lon;
  final double elevationY; // Flyover / bridge height in meters
  final bool isRoundabout;
  final bool isRailwayCrossing;

  const OsmRoadNode({
    required this.id,
    required this.nameBn,
    required this.lat,
    required this.lon,
    this.elevationY = 0.0,
    this.isRoundabout = false,
    this.isRailwayCrossing = false,
  });

  /// Converts real Dhaka GPS coordinates to local 3D metric coordinates (meters)
  /// anchored at Science Lab (23.7389, 90.3836).
  Vector3 toWorld3D() {
    const originLat = 23.7389;
    const originLon = 90.3836;
    const metersPerLat = 111320.0;
    final metersPerLon = 111320.0 * cos(originLat * pi / 180.0);
    // Scaled down 1:8 for fun mobile rickshaw pacing while preserving exact Dhaka geometry
    const scale = 0.125;
    final x = (lon - originLon) * metersPerLon * scale;
    final z = (lat - originLat) * metersPerLat * scale;
    return Vector3(x, elevationY, z);
  }
}

class OsmRoadEdge {
  final String fromId;
  final String toId;
  final double roadWidthMeters;
  final String locationId;
  final bool isFlyover;
  final bool isVillage;

  const OsmRoadEdge({
    required this.fromId,
    required this.toId,
    required this.roadWidthMeters,
    required this.locationId,
    this.isFlyover = false,
    this.isVillage = false,
  });
}

/// Real geographical Dhaka road layout derived from OpenStreetMap coordinates.
class DhakaOsmMap {
  static const List<OsmRoadNode> nodes = [
    OsmRoadNode(id: 'new_market', nameBn: 'নিউ মার্কেট', lat: 23.7330, lon: 90.3838),
    OsmRoadNode(id: 'nilkhet', nameBn: 'নীলক্ষেত মোড়', lat: 23.7335, lon: 90.3870, isRoundabout: true),
    OsmRoadNode(id: 'science_lab', nameBn: 'সাইন্স ল্যাব মোড়', lat: 23.7389, lon: 90.3836, isRoundabout: true),
    OsmRoadNode(id: 'kalabagan', nameBn: 'কলাবাগান', lat: 23.7458, lon: 90.3821),
    OsmRoadNode(id: 'dhanmondi', nameBn: 'ধানমন্ডি ২৭', lat: 23.7518, lon: 90.3768),
    OsmRoadNode(id: 'farmgate', nameBn: 'ফার্মগেট', lat: 23.7561, lon: 90.3872, elevationY: 2.5),
    OsmRoadNode(id: 'karwan_bazar', nameBn: 'কারওয়ান বাজার', lat: 23.7509, lon: 90.3932, isRailwayCrossing: true),
    OsmRoadNode(id: 'banglamotor', nameBn: 'বাংলামোটর', lat: 23.7460, lon: 90.3945),
    OsmRoadNode(id: 'shahbagh', nameBn: 'শাহবাগ মোড়', lat: 23.7388, lon: 90.3958, isRoundabout: true),
    OsmRoadNode(id: 'motijheel', nameBn: 'মতিঝিল শাপলা চত্বর', lat: 23.7290, lon: 90.4208, isRoundabout: true),
    OsmRoadNode(id: 'old_dhaka', nameBn: 'পুরান ঢাকা চকবাজার', lat: 23.7155, lon: 90.3958),
    OsmRoadNode(id: 'lalbagh', nameBn: 'লালবাগ কেল্লা', lat: 23.7190, lon: 90.3881),
    OsmRoadNode(id: 'mirpur', nameBn: 'মিরপুর ১০ গোলচত্বর', lat: 23.8069, lon: 90.3687, isRoundabout: true),
    OsmRoadNode(id: 'mirpur_1', nameBn: 'মিরপুর ১', lat: 23.7956, lon: 90.3536),
    OsmRoadNode(id: 'residential', nameBn: 'উত্তরা সেক্টর ৭', lat: 23.8680, lon: 90.4005),
    OsmRoadNode(id: 'village', nameBn: 'কেরানীগঞ্জ গ্রাম', lat: 23.6980, lon: 90.3850),
  ];

  static const List<OsmRoadEdge> edges = [
    OsmRoadEdge(fromId: 'old_dhaka', toId: 'lalbagh', roadWidthMeters: 6.5, locationId: 'old_dhaka'),
    OsmRoadEdge(fromId: 'lalbagh', toId: 'new_market', roadWidthMeters: 7.5, locationId: 'old_dhaka'),
    OsmRoadEdge(fromId: 'new_market', toId: 'nilkhet', roadWidthMeters: 9.0, locationId: 'new_market'),
    OsmRoadEdge(fromId: 'new_market', toId: 'science_lab', roadWidthMeters: 10.5, locationId: 'new_market'),
    OsmRoadEdge(fromId: 'science_lab', toId: 'kalabagan', roadWidthMeters: 11.0, locationId: 'dhanmondi'),
    OsmRoadEdge(fromId: 'kalabagan', toId: 'dhanmondi', roadWidthMeters: 10.5, locationId: 'dhanmondi'),
    OsmRoadEdge(fromId: 'dhanmondi', toId: 'farmgate', roadWidthMeters: 11.5, locationId: 'farmgate', isFlyover: true),
    OsmRoadEdge(fromId: 'farmgate', toId: 'karwan_bazar', roadWidthMeters: 12.0, locationId: 'farmgate'),
    OsmRoadEdge(fromId: 'karwan_bazar', toId: 'banglamotor', roadWidthMeters: 11.5, locationId: 'farmgate'),
    OsmRoadEdge(fromId: 'banglamotor', toId: 'shahbagh', roadWidthMeters: 11.0, locationId: 'new_market'),
    OsmRoadEdge(fromId: 'shahbagh', toId: 'nilkhet', roadWidthMeters: 10.0, locationId: 'new_market'),
    OsmRoadEdge(fromId: 'shahbagh', toId: 'motijheel', roadWidthMeters: 12.5, locationId: 'motijheel'),
    OsmRoadEdge(fromId: 'mirpur', toId: 'mirpur_1', roadWidthMeters: 12.0, locationId: 'mirpur'),
    OsmRoadEdge(fromId: 'mirpur', toId: 'farmgate', roadWidthMeters: 12.0, locationId: 'mirpur'),
    OsmRoadEdge(fromId: 'farmgate', toId: 'residential', roadWidthMeters: 12.5, locationId: 'residential'),
    OsmRoadEdge(fromId: 'old_dhaka', toId: 'village', roadWidthMeters: 6.8, locationId: 'village', isVillage: true),
  ];

  static OsmRoadNode nodeById(String id) =>
      nodes.firstWhere((n) => n.id == id, orElse: () => nodes.first);
}
