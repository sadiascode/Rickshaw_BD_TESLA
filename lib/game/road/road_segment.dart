enum IntersectionType {
  none,
  leftBranch,
  rightBranch,
  fourWay,
  roundabout,
}

class RoadSegment {
  final int index;
  final double zStart;
  final double zEnd;
  final double curvature; // < 0 left bend, > 0 right bend
  final double elevation; // vertical slope
  final double widthFactor; // 0.72 narrow Old Dhaka .. 1.25 wide avenue
  final IntersectionType intersection;
  final bool hasCrosswalk;
  final double? potholeLaneX;
  final String locationId;
  final String? subAreaBn;

  const RoadSegment({
    required this.index,
    required this.zStart,
    required this.zEnd,
    this.curvature = 0.0,
    this.elevation = 0.0,
    this.widthFactor = 1.0,
    this.intersection = IntersectionType.none,
    this.hasCrosswalk = false,
    this.potholeLaneX,
    required this.locationId,
    this.subAreaBn,
  });

  double get length => zEnd - zStart;
}
