import 'package:flutter/material.dart';

enum TrafficType {
  localBus,
  cngAuto,
  car,
  motorcycle,
  otherRickshaw,
  pedestrian,
}

class TrafficVehicle {
  final String id;
  final TrafficType type;
  double laneX; // -0.85 .. +0.85 across road width
  double roadZ; // Distance along road
  double speed; // m/s in game units
  final Color primaryColor;
  final Color accentColor;
  final String? labelBn;
  bool isHonkedAt;

  TrafficVehicle({
    required this.id,
    required this.type,
    required this.laneX,
    required this.roadZ,
    required this.speed,
    required this.primaryColor,
    required this.accentColor,
    this.labelBn,
    this.isHonkedAt = false,
  });

  double get halfWidth {
    switch (type) {
      case TrafficType.localBus:
        return 0.20;
      case TrafficType.car:
        return 0.15;
      case TrafficType.cngAuto:
        return 0.12;
      case TrafficType.otherRickshaw:
        return 0.11;
      case TrafficType.motorcycle:
        return 0.07;
      case TrafficType.pedestrian:
        return 0.05;
    }
  }
}
