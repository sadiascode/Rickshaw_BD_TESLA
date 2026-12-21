import 'dart:math';
import 'package:flutter/material.dart';
import 'package:rickshaw_game/core/constants/dhaka_locations.dart';
import 'package:rickshaw_game/game/conversation/dialogue_manager.dart';
import 'package:rickshaw_game/game/road/road_network.dart';
import 'package:rickshaw_game/models/game_mode.dart';
import 'package:rickshaw_game/models/passenger_mission.dart';
import 'package:rickshaw_game/models/rickshaw_config.dart';
import 'package:rickshaw_game/models/traffic_vehicle.dart';

class RoadsideProp {
  final String id;
  final int kind; // 0: tea stall, 1: grocery, 2: street food, 3: apartment/building, 4: tree, 5: repair shop
  final bool isLeft;
  double roadZ;
  final String labelBn;
  final Color color;
  final int stories;

  RoadsideProp({
    required this.id,
    required this.kind,
    required this.isLeft,
    required this.roadZ,
    required this.labelBn,
    required this.color,
    this.stories = 2,
  });
}

class RainDrop {
  double x;
  double y;
  double speed;
  double length;
  RainDrop(this.x, this.y, this.speed, this.length);
}

enum TrafficLightState { green, yellow, red }

class RickshawEngine extends ChangeNotifier {
  final Random _rng = Random();
  final RoadNetwork roadNetwork = RoadNetwork();

  // Mode & Location
  GameMode mode = GameMode.career;
  CameraViewMode cameraMode = CameraViewMode.chase3D;
  DhakaLocation currentLocation = DhakaLocations.all.first;
  String currentSubAreaBn = 'নিউ মার্কেট';
  RickshawConfig rickshawConfig = const RickshawConfig();

  // Physics
  double speedMs = 0.0;
  double playerLaneX = 0.25;
  double roadZ = 0.0;
  double wheelRotation = 0.0;
  double steerVisual = 0.0;
  double roadCurve = 0.0;
  double playerHeadingOffset = 0.0;
  double suspensionBounce = 0.0;
  double crashShake = 0.0;
  double sessionDistanceKm = 0.0;

  // Controls
  bool isAccelerating = false;
  bool isBraking = false;
  bool isSteeringLeft = false;
  bool isSteeringRight = false;
  double steeringSensitivity = 1.0;

  // Traffic & Props
  final List<TrafficVehicle> traffic = [];
  final List<RoadsideProp> props = [];
  final List<RainDrop> rainDrops = [];

  // Traffic Light
  double nextLightZ = 180.0;
  TrafficLightState lightState = TrafficLightState.green;
  double _lightTimer = 0.0;

  // Passenger Mission
  PassengerMission? activeMission;
  int crashesThisRide = 0;
  double? challengeTimeRemaining;
  bool _spokenTurn = false;
  bool _spokenHalfway = false;
  bool _spokenNearDest = false;
  bool _spokenArrived = false;

  // Callbacks
  void Function(String passengerLine, String driverLine, String passengerName)?
      onTwoWayExchange;
  void Function(String driverLine)? onDriverSpeak;
  void Function()? onCollision;
  void Function()? onPassengerRequest;
  void Function()? onArrivedAtDestination;

  double get speedKmh => speedMs * 3.6;

  void initSession({
    required GameMode gameMode,
    required DhakaLocation location,
    required RickshawConfig config,
    required double sensitivity,
  }) {
    mode = gameMode;
    currentLocation = location;
    currentSubAreaBn = location.nameBn;
    rickshawConfig = config;
    steeringSensitivity = sensitivity;

    speedMs = 0.0;
    playerLaneX = 0.25;
    roadZ = 0.0;
    wheelRotation = 0.0;
    steerVisual = 0.0;
    playerHeadingOffset = 0.0;
    suspensionBounce = 0.0;
    crashShake = 0.0;
    sessionDistanceKm = 0.0;
    crashesThisRide = 0;
    activeMission = null;
    challengeTimeRemaining = null;
    nextLightZ = 160.0;
    lightState = TrafficLightState.green;
    _lightTimer = 0.0;

    roadNetwork.initForLocation(location.id);
    _initTraffic();
    _initProps();
    _initRain();

    if (mode != GameMode.freeRide) {
      _spawnNextPassenger();
    }
    notifyListeners();
  }

  void toggleCamera() {
    cameraMode = cameraMode == CameraViewMode.chase3D
        ? CameraViewMode.topDown
        : CameraViewMode.chase3D;
    notifyListeners();
  }

  void _initTraffic() {
    traffic.clear();
    for (var i = 0; i < 14; i++) {
      traffic.add(_createTrafficVehicle(roadZ + 32 + i * 22.0, 'tr_$i'));
    }
  }

  TrafficVehicle _createTrafficVehicle(double z, String id) {
    final roll = _rng.nextDouble();
    final laneChoices = [-0.62, -0.25, 0.24, 0.62];
    final laneX = laneChoices[_rng.nextInt(laneChoices.length)];
    final isOncoming = laneX < 0;

    if (roll < 0.20) {
      return TrafficVehicle(
        id: id,
        type: TrafficType.localBus,
        laneX: laneX,
        roadZ: z,
        speed: isOncoming ? -8.5 : 7.5,
        primaryColor: _rng.nextBool()
            ? const Color(0xFFB71C1C)
            : const Color(0xFF1B5E20),
        accentColor: const Color(0xFFFFCA28),
        labelBn: _rng.nextBool() ? 'মিরপুর-১০' : 'সদরঘাট',
      );
    } else if (roll < 0.44) {
      return TrafficVehicle(
        id: id,
        type: TrafficType.cngAuto,
        laneX: laneX,
        roadZ: z,
        speed: isOncoming ? -9.5 : 8.5,
        primaryColor: const Color(0xFF1B5E20),
        accentColor: const Color(0xFFFFB800),
        labelBn: 'CNG',
      );
    } else if (roll < 0.66) {
      return TrafficVehicle(
        id: id,
        type: TrafficType.otherRickshaw,
        laneX: laneX,
        roadZ: z,
        speed: isOncoming ? -5.5 : 5.0,
        primaryColor: const [
          Color(0xFFC62828),
          Color(0xFF00695C),
          Color(0xFF1565C0),
          Color(0xFFAD1457),
        ][_rng.nextInt(4)],
        accentColor: const Color(0xFFFFB800),
      );
    } else if (roll < 0.84) {
      return TrafficVehicle(
        id: id,
        type: TrafficType.car,
        laneX: laneX,
        roadZ: z,
        speed: isOncoming ? -11.0 : 10.0,
        primaryColor: const [
          Color(0xFFB0BEC5),
          Color(0xFF263238),
          Color(0xFF1565C0),
          Color(0xFFECEFF1),
        ][_rng.nextInt(4)],
        accentColor: Colors.white,
      );
    } else if (roll < 0.88) {
      return TrafficVehicle(
        id: id,
        type: TrafficType.motorcycle,
        laneX: laneX,
        roadZ: z,
        speed: isOncoming ? -12.0 : 11.0,
        primaryColor: const Color(0xFF1C1C1C),
        accentColor: const Color(0xFFD50000),
      );
    } else if (roll < 0.95) {
      return TrafficVehicle(
        id: id,
        type: TrafficType.truck,
        laneX: laneX,
        roadZ: z,
        speed: isOncoming ? -7.0 : 6.5,
        primaryColor: const [
          Color(0xFF424242),
          Color(0xFF37474F),
          Color(0xFF263238),
        ][_rng.nextInt(3)],
        accentColor: const Color(0xFFFF6F00),
        labelBn: _rng.nextBool() ? 'মালবাহী' : 'ট্রাক',
      );
    } else if (roll < 0.98) {
      return TrafficVehicle(
        id: id,
        type: TrafficType.van,
        laneX: laneX,
        roadZ: z,
        speed: isOncoming ? -9.0 : 8.2,
        primaryColor: const [
          Color(0xFFFFC107),
          Color(0xFF795548),
          Color(0xFF607D8B),
        ][_rng.nextInt(3)],
        accentColor: Colors.white,
        labelBn: 'মিনি ভ্যান',
      );
    } else {
      final crossing = _rng.nextBool();
      return TrafficVehicle(
        id: id,
        type: TrafficType.pedestrian,
        laneX: crossing ? -0.92 : 0.92,
        roadZ: z,
        speed: crossing ? 0.6 : 0.9,
        primaryColor: const [
          Color(0xFF006A4E),
          Color(0xFF4E342E),
          Color(0xFF283593),
          Color(0xFF880E4F),
        ][_rng.nextInt(4)],
        accentColor: const Color(0xFFD7A87E),
      );
    }
  }

  void _initProps() {
    props.clear();
    final signs = currentLocation.roadsideSignsBn;
    for (var i = 0; i < 24; i++) {
      final kind = currentLocation.isVillage
          ? (i % 3 == 0 ? 0 : 4)
          : (i % 6);
      props.add(
        RoadsideProp(
          id: 'prop_$i',
          kind: kind,
          isLeft: i.isEven,
          roadZ: 10.0 + i * 13.0,
          labelBn: signs[i % signs.length],
          color: const [
            Color(0xFF5D4037),
            Color(0xFF455A64),
            Color(0xFF6D4C41),
            Color(0xFF37474F),
            Color(0xFF4E342E),
          ][i % 5],
          stories: 1 + (i % 4),
        ),
      );
    }
  }

  void _initRain() {
    rainDrops.clear();
    for (var i = 0; i < 75; i++) {
      rainDrops.add(
        RainDrop(
          _rng.nextDouble(),
          _rng.nextDouble(),
          0.9 + _rng.nextDouble() * 0.8,
          12 + _rng.nextDouble() * 14,
        ),
      );
    }
  }

  static const double metersPerGameKm = 125.0;

  void _spawnNextPassenger() {
    final destinations =
        DhakaLocations.all.where((l) => l.id != currentLocation.id).toList();
    final dest = destinations[_rng.nextInt(destinations.length)];
    // Tuned so passenger ride takes ~20-25 seconds + 1-2s payment confirmation (~28-30s total)
    final distKm = 1.8 + _rng.nextInt(5) * 0.12;
    final fare = (currentLocation.baseFare + distKm * 22).round();
    final bonus = mode == GameMode.challenge ? 40 : 15;
    final spawnZ = roadZ + 42.0;
    final destZ = spawnZ + distKm * metersPerGameKm;

    final names = ['করিম সাহেব', 'নুসরাত আপু', 'তানভীর ভাই', 'রহিমা খালা', 'সাকিব'];
    final name = names[_rng.nextInt(names.length)];
    final greeting = DialogueManager.passengerGreeting(dest, _rng.nextInt(4));

    activeMission = PassengerMission(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      passengerName: name,
      pickup: currentLocation,
      destination: dest,
      totalDistanceKm: distKm,
      remainingDistanceKm: distKm,
      estimatedFare: fare,
      bonusPotential: bonus,
      spawnRoadZ: spawnZ,
      spawnLaneX: 0.78,
      destinationRoadZ: destZ,
      timeLimitSeconds: mode == GameMode.challenge ? distKm * 24.0 : null,
      status: MissionStatus.waitingAtRoadside,
      greetingBn: greeting,
    );

    _spokenTurn = false;
    _spokenHalfway = false;
    _spokenNearDest = false;
    _spokenArrived = false;
  }

  void acceptMission({int? agreedFare}) {
    if (activeMission == null) return;
    crashesThisRide = 0;
    final m = activeMission!;
    activeMission = m.copyWith(
      status: MissionStatus.ridingToDestination,
      estimatedFare: agreedFare ?? m.estimatedFare,
    );

    // Build connected multi-zone route segments ahead!
    final waypoints = roadNetwork.getWaypointsBn(m.pickup, m.destination);
    // Spread waypoints across the actual pickup-to-drop distance. A longer
    // span pushes the later stops past destinationRoadZ, so the ride ends
    // before the player reaches them.
    roadNetwork.rebuildAhead(
      fromZ: roadZ,
      totalMeters: m.destinationRoadZ - roadZ,
      fromLocationId: m.pickup.id,
      toLocationId: m.destination.id,
      waypointsBn: waypoints,
    );
    if (roadNetwork.segments.isNotEmpty) {
      roadNetwork.appendRouteSegments(
        startZ: roadNetwork.segments.last.zEnd,
        totalMeters: 240,
        fromLocationId: m.destination.id,
        toLocationId: m.destination.id,
        waypointsBn: [m.destination.nameBn],
      );
    }

    if (mode == GameMode.challenge && activeMission!.timeLimitSeconds != null) {
      challengeTimeRemaining = activeMission!.timeLimitSeconds;
    }
    notifyListeners();
  }

  void rejectMission() {
    activeMission = null;
    if (mode != GameMode.freeRide) {
      _spawnNextPassenger();
    }
    notifyListeners();
  }

  PassengerMission? completeDropOff() {
    final completed = activeMission;
    if (completed == null) return null;
    currentLocation = completed.destination;
    currentSubAreaBn = completed.destination.nameBn;
    activeMission = null;
    challengeTimeRemaining = null;
    if (mode != GameMode.freeRide) {
      _spawnNextPassenger();
    }
    notifyListeners();
    return completed;
  }

  void triggerHorn() {
    for (final v in traffic) {
      if ((v.roadZ - roadZ).abs() < 42 && (v.laneX - playerLaneX).abs() < 0.38) {
        v.isHonkedAt = true;
        v.laneX = (v.laneX + (v.laneX >= playerLaneX ? 0.16 : -0.16))
            .clamp(-0.78, 0.78);
      }
    }
    notifyListeners();
  }

  void update(double dt, {required bool isRainy}) {
    if (dt <= 0 || dt > 0.1) dt = 0.016;

    // Ensure road network segments stay populated ahead
    roadNetwork.ensureAhead(roadZ, currentLocation.id);
    final seg = roadNetwork.segmentAt(roadZ);
    if (seg.locationId != currentLocation.id) {
      currentLocation = DhakaLocations.byId(seg.locationId);
    }
    if (seg.subAreaBn != null) {
      currentSubAreaBn = seg.subAreaBn!;
    }

    // 1. Speed & Acceleration
    final maxSpeedMs = rickshawConfig.effectiveMaxSpeedKmh / 3.6;
    final accelRate = 6.5 * rickshawConfig.effectiveAccel;
    final brakeRate = 12.0 * rickshawConfig.effectiveBrake;
    final rainGrip = isRainy ? 0.85 : 1.0;

    if (isAccelerating) {
      speedMs = (speedMs + accelRate * rainGrip * dt).clamp(0.0, maxSpeedMs);
    } else if (isBraking) {
      speedMs = (speedMs - brakeRate * rainGrip * dt).clamp(0.0, maxSpeedMs);
    } else {
      speedMs = (speedMs - 0.8 * dt).clamp(0.0, maxSpeedMs);
    }

    // 2. Steering + Centrifugal Curve Drift
    final steerTarget =
        (isSteeringRight ? 1.0 : 0.0) - (isSteeringLeft ? 1.0 : 0.0);
    steerVisual += (steerTarget - steerVisual) * (10.0 * dt).clamp(0.0, 1.0);
    playerHeadingOffset +=
        (steerTarget * 0.25 - playerHeadingOffset) * (6.0 * dt).clamp(0.0, 1.0);

    final maxLane = (0.82 * seg.widthFactor).clamp(0.65, 0.92);
    if (speedMs > 0.3) {
      final turnSpeed =
          1.25 * steeringSensitivity * rickshawConfig.preset.handlingFactor * rainGrip;
      // Centrifugal pull on curves so player actually steers into bends!
      final centrifugal = -seg.curvature * (speedMs / maxSpeedMs) * 0.42;
      playerLaneX =
          (playerLaneX + (steerTarget * turnSpeed + centrifugal) * dt)
              .clamp(-maxLane, maxLane);
    }

    // 3. Forward Motion & Suspension
    final dz = speedMs * dt;
    roadZ += dz;
    sessionDistanceKm += dz / 180.0;
    wheelRotation += dz * 2.8;
    roadCurve = seg.curvature;

    // Pothole suspension bounce
    var bounceTarget = sin(roadZ * 1.4) * (speedMs / maxSpeedMs) * 1.2;
    if (seg.potholeLaneX != null &&
        (playerLaneX - seg.potholeLaneX!).abs() < 0.16 &&
        speedMs > 2.0) {
      bounceTarget += 4.5;
    }
    suspensionBounce += (bounceTarget - suspensionBounce) * (12.0 * dt).clamp(0.0, 1.0);

    if (crashShake > 0) {
      crashShake = (crashShake - dt * 3.0).clamp(0.0, 1.0);
    }

    // 4. Rain
    if (isRainy) {
      for (final r in rainDrops) {
        r.y += r.speed * dt;
        r.x -= 0.18 * dt;
        if (r.y > 1.0) {
          r.y = -0.05;
          r.x = _rng.nextDouble();
        }
        if (r.x < 0.0) r.x += 1.0;
      }
    }

    // 5. Traffic Light Cycle
    _lightTimer += dt;
    if (_lightTimer > 14.0) {
      _lightTimer = 0.0;
      lightState = TrafficLightState.green;
    } else if (_lightTimer > 10.0) {
      lightState = TrafficLightState.red;
    } else if (_lightTimer > 8.5) {
      lightState = TrafficLightState.yellow;
    } else {
      lightState = TrafficLightState.green;
    }
    if (roadZ > nextLightZ + 12) {
      nextLightZ += 220.0;
    }

    // 6. Natural Traffic AI
    for (var i = 0; i < traffic.length; i++) {
      final v = traffic[i];
      final nearLight =
          (v.roadZ - nextLightZ).abs() < 18 && lightState == TrafficLightState.red;

      double effectiveSpeed = v.speed;
      if (nearLight && v.speed > 0) {
        effectiveSpeed = 0.2; // Bus/car stops at red signal
      } else if (v.type == TrafficType.localBus &&
          (v.roadZ % 95) < 12 &&
          v.speed > 0) {
        effectiveSpeed = 0.6; // Bus pauses at bus stop
      } else if (v.type == TrafficType.motorcycle && v.speed > 0) {
        // Motorcycles weave slightly to overtake
        v.laneX = (v.laneX + sin(roadZ * 0.05 + i) * 0.15 * dt)
            .clamp(-0.78, 0.78);
      } else if (v.type == TrafficType.pedestrian) {
        // Pedestrians occasionally cross at crosswalks
        final vSeg = roadNetwork.segmentAt(v.roadZ);
        if (vSeg.hasCrosswalk) {
          v.laneX = (v.laneX + (v.id.hashCode.isEven ? 0.22 : -0.22) * dt)
              .clamp(-0.92, 0.92);
        }
      }

      v.roadZ += effectiveSpeed * dt;

      if (v.roadZ < roadZ - 18 || v.roadZ > roadZ + 280) {
        traffic[i] =
            _createTrafficVehicle(roadZ + 150 + _rng.nextDouble() * 90, v.id);
      }

      // Collision detection
      final zDist = (v.roadZ - roadZ).abs();
      final xDist = (v.laneX - playerLaneX).abs();
      if (zDist < 3.2 && xDist < (v.halfWidth + 0.11) && speedMs > 2.0) {
        speedMs *= 0.28;
        crashShake = 1.0;
        crashesThisRide++;
        v.roadZ += 6.0;
        onCollision?.call();
      }
    }

    // 7. Recycle Roadside Props with location-specific signs
    final signs = currentLocation.roadsideSignsBn;
    for (var i = 0; i < props.length; i++) {
      if (props[i].roadZ < roadZ - 10) {
        final nextZ = props[i].roadZ + 312.0;
        props[i] = RoadsideProp(
          id: props[i].id,
          kind: currentLocation.isVillage
              ? (i % 3 == 0 ? 0 : 4)
              : (i % 6),
          isLeft: props[i].isLeft,
          roadZ: nextZ,
          labelBn: signs[i % signs.length],
          color: props[i].color,
          stories: props[i].stories,
        );
      }
    }

    // 8. Passenger Mission Lifecycle + Two-Way Bangla Exchanges
    if (activeMission != null) {
      final m = activeMission!;
      if (m.status == MissionStatus.waitingAtRoadside) {
        final distToPickup = m.spawnRoadZ - roadZ;
        if (distToPickup <= 14.0 && distToPickup >= -8.0) {
          speedMs *= 0.2;
          isAccelerating = false;
          activeMission = m.copyWith(status: MissionStatus.requestingPickup);
          onPassengerRequest?.call();
        } else if (distToPickup < -12.0) {
          _spawnNextPassenger();
        }
      } else if (m.status == MissionStatus.ridingToDestination) {
        if (challengeTimeRemaining != null) {
          challengeTimeRemaining =
              (challengeTimeRemaining! - dt).clamp(0.0, 999.0);
        }

        final remMeters = (m.destinationRoadZ - roadZ).clamp(0.0, 9999.0);
        final remKm = remMeters / metersPerGameKm;
        activeMission = m.copyWith(remainingDistanceKm: remKm);

        final progress = 1.0 - (remKm / m.totalDistanceKm);
        if (progress > 0.28 && !_spokenTurn) {
          _spokenTurn = true;
          onTwoWayExchange?.call(
            DialogueManager.passengerHurry,
            DialogueManager.driverTraffic,
            m.passengerName,
          );
        } else if (progress > 0.58 && !_spokenHalfway) {
          _spokenHalfway = true;
          onTwoWayExchange?.call(
            DialogueManager.passengerHowFar,
            DialogueManager.driverAlmostThere,
            m.passengerName,
          );
        } else if (remKm <= 0.20 && remKm > 0.02 && !_spokenNearDest) {
          _spokenNearDest = true;
          onTwoWayExchange?.call(
            DialogueManager.passengerDropHere,
            DialogueManager.driverAlmostThere,
            m.passengerName,
          );
        } else if (remKm <= 0.01 && !_spokenArrived) {
          _spokenArrived = true;
          speedMs = 0.0;
          isAccelerating = false;
          activeMission = m.copyWith(
            remainingDistanceKm: 0.0,
            status: MissionStatus.arrivedAtDestination,
          );
          onDriverSpeak?.call(DialogueManager.driverArrived);
          onArrivedAtDestination?.call();
        }
      }
    }

    notifyListeners();
  }
}
