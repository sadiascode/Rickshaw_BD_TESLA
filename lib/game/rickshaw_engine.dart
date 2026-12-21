import 'dart:math';
import 'package:flutter/material.dart';
import 'package:rickshaw_game/core/constants/dhaka_locations.dart';
import 'package:rickshaw_game/models/game_mode.dart';
import 'package:rickshaw_game/models/passenger_mission.dart';
import 'package:rickshaw_game/models/rickshaw_config.dart';
import 'package:rickshaw_game/models/traffic_vehicle.dart';

class RoadsideProp {
  final String id;
  final int kind; // 0: tea stall, 1: grocery, 2: street food, 3: signboard, 4: tree, 5: rickshaw stand
  final bool isLeft;
  double roadZ;
  final String labelBn;
  final Color color;

  RoadsideProp({
    required this.id,
    required this.kind,
    required this.isLeft,
    required this.roadZ,
    required this.labelBn,
    required this.color,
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

  // Mode & Location
  GameMode mode = GameMode.career;
  CameraViewMode cameraMode = CameraViewMode.chase25D;
  DhakaLocation currentLocation = DhakaLocations.all.first;
  RickshawConfig rickshawConfig = const RickshawConfig();

  // Physics
  double speedMs = 0.0; // meters/sec
  double playerLaneX = 0.25; // -0.82 to +0.82
  double roadZ = 0.0; // meters traveled
  double wheelRotation = 0.0;
  double steerVisual = 0.0; // -1..1 for turning animation
  double roadCurve = 0.0;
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
  bool _spokenHalfway = false;
  bool _spokenTurn = false;
  bool _spokenNearDest = false;
  bool _spokenArrived = false;

  // Callbacks to UI / Audio / Voice
  void Function(String banglaText)? onVoiceMessage;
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
    rickshawConfig = config;
    steeringSensitivity = sensitivity;

    speedMs = 0.0;
    playerLaneX = 0.25;
    roadZ = 0.0;
    wheelRotation = 0.0;
    steerVisual = 0.0;
    crashShake = 0.0;
    sessionDistanceKm = 0.0;
    crashesThisRide = 0;
    activeMission = null;
    challengeTimeRemaining = null;
    nextLightZ = 180.0;
    lightState = TrafficLightState.green;
    _lightTimer = 0.0;

    _initTraffic();
    _initProps();
    _initRain();

    if (mode != GameMode.freeRide) {
      _spawnNextPassenger();
    }
    notifyListeners();
  }

  void toggleCamera() {
    cameraMode = cameraMode == CameraViewMode.chase25D
        ? CameraViewMode.topDown
        : CameraViewMode.chase25D;
    notifyListeners();
  }

  void _initTraffic() {
    traffic.clear();
    for (var i = 0; i < 12; i++) {
      traffic.add(_createTrafficVehicle(roadZ + 35 + i * 24.0, 'tr_$i'));
    }
  }

  TrafficVehicle _createTrafficVehicle(double z, String id) {
    final roll = _rng.nextDouble();
    final laneChoices = [-0.62, -0.25, 0.22, 0.62];
    final laneX = laneChoices[_rng.nextInt(laneChoices.length)];
    final isOncoming = laneX < 0;

    if (roll < 0.20) {
      return TrafficVehicle(
        id: id,
        type: TrafficType.localBus,
        laneX: laneX,
        roadZ: z,
        speed: isOncoming ? -6.5 : 5.5,
        primaryColor: _rng.nextBool() ? const Color(0xFFC62828) : const Color(0xFF2E7D32),
        accentColor: const Color(0xFFFFD54F),
        labelBn: _rng.nextBool() ? 'মিরপুর-১০' : 'সদরঘাট',
      );
    } else if (roll < 0.44) {
      return TrafficVehicle(
        id: id,
        type: TrafficType.cngAuto,
        laneX: laneX,
        roadZ: z,
        speed: isOncoming ? -7.5 : 6.8,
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
        speed: isOncoming ? -4.2 : 3.8,
        primaryColor: Colors.primaries[_rng.nextInt(Colors.primaries.length)],
        accentColor: const Color(0xFFFFB800),
      );
    } else if (roll < 0.84) {
      return TrafficVehicle(
        id: id,
        type: TrafficType.car,
        laneX: laneX,
        roadZ: z,
        speed: isOncoming ? -8.5 : 7.5,
        primaryColor: const [
          Color(0xFFCFD8DC),
          Color(0xFF37474F),
          Color(0xFF1565C0),
        ][_rng.nextInt(3)],
        accentColor: Colors.white,
      );
    } else if (roll < 0.94) {
      return TrafficVehicle(
        id: id,
        type: TrafficType.motorcycle,
        laneX: laneX,
        roadZ: z,
        speed: isOncoming ? -9.0 : 8.2,
        primaryColor: const Color(0xFF212121),
        accentColor: const Color(0xFFF42A41),
      );
    } else {
      return TrafficVehicle(
        id: id,
        type: TrafficType.pedestrian,
        laneX: _rng.nextBool() ? -0.88 : 0.88,
        roadZ: z,
        speed: 0.9,
        primaryColor: const Color(0xFF006A4E),
        accentColor: const Color(0xFFFFCC80),
      );
    }
  }

  void _initProps() {
    props.clear();
    final signs = currentLocation.roadsideSignsBn;
    for (var i = 0; i < 20; i++) {
      final kind = currentLocation.isVillage
          ? (i % 3 == 0 ? 0 : 4)
          : (i % 6);
      props.add(
        RoadsideProp(
          id: 'prop_$i',
          kind: kind,
          isLeft: i.isEven,
          roadZ: 12.0 + i * 14.0,
          labelBn: signs[i % signs.length],
          color: const [
            Color(0xFFE65100),
            Color(0xFF006A4E),
            Color(0xFFC62828),
            Color(0xFF1565C0),
          ][i % 4],
        ),
      );
    }
  }

  void _initRain() {
    rainDrops.clear();
    for (var i = 0; i < 70; i++) {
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

  void _spawnNextPassenger() {
    final destinations =
        DhakaLocations.all.where((l) => l.id != currentLocation.id).toList();
    final dest = destinations[_rng.nextInt(destinations.length)];
    // Game world distance 0.8 - 2.6 KM scaled nicely for fun mobile pacing
    // (180m in-engine = 1.0 displayed KM so rides take ~20-40 seconds)
    final distKm = 1.2 + _rng.nextInt(15) * 0.1;
    final fare = (currentLocation.baseFare + distKm * 22).round();
    final bonus = mode == GameMode.challenge ? 40 : 15;
    final spawnZ = roadZ + 45.0;
    final destZ = spawnZ + distKm * 180.0;

    final names = ['করিম সাহেব', 'নুসরাত আপু', 'তানভীর ভাই', 'রহিমা খালা', 'সাকিব'];
    final name = names[_rng.nextInt(names.length)];
    final greeting =
        'ভাই, আমাকে ${currentLocation.nameBn} থেকে ${dest.nameBn} নিয়ে যাবেন?';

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

    _spokenHalfway = false;
    _spokenTurn = false;
    _spokenNearDest = false;
    _spokenArrived = false;
  }

  void acceptMission() {
    if (activeMission == null) return;
    crashesThisRide = 0;
    activeMission = activeMission!.copyWith(
      status: MissionStatus.ridingToDestination,
    );
    if (mode == GameMode.challenge && activeMission!.timeLimitSeconds != null) {
      challengeTimeRemaining = activeMission!.timeLimitSeconds;
    }
    onVoiceMessage?.call(
      'ভাই, আমাকে ${activeMission!.pickup.nameBn} থেকে ${activeMission!.destination.nameBn} নিয়ে যাবেন।',
    );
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
      if ((v.roadZ - roadZ).abs() < 40 && (v.laneX - playerLaneX).abs() < 0.35) {
        v.isHonkedAt = true;
        // Nudge vehicle slightly away
        v.laneX = (v.laneX + (v.laneX >= playerLaneX ? 0.14 : -0.14))
            .clamp(-0.78, 0.78);
      }
    }
    notifyListeners();
  }

  void update(double dt, {required bool isRainy}) {
    if (dt <= 0 || dt > 0.1) dt = 0.016;

    // 1. Speed & Acceleration
    final maxSpeedMs = rickshawConfig.effectiveMaxSpeedKmh / 3.6;
    final accelRate = 4.2 * rickshawConfig.effectiveAccel;
    final brakeRate = 9.5 * rickshawConfig.effectiveBrake;
    final rainGrip = isRainy ? 0.85 : 1.0;

    if (isAccelerating) {
      speedMs = (speedMs + accelRate * rainGrip * dt).clamp(0.0, maxSpeedMs);
    } else if (isBraking) {
      speedMs = (speedMs - brakeRate * rainGrip * dt).clamp(0.0, maxSpeedMs);
    } else {
      // Natural friction
      speedMs = (speedMs - 1.6 * dt).clamp(0.0, maxSpeedMs);
    }

    // 2. Steering
    final steerTarget = (isSteeringRight ? 1.0 : 0.0) - (isSteeringLeft ? 1.0 : 0.0);
    steerVisual += (steerTarget - steerVisual) * (10.0 * dt).clamp(0.0, 1.0);

    if (speedMs > 0.3) {
      final turnSpeed =
          1.25 * steeringSensitivity * rickshawConfig.preset.handlingFactor * rainGrip;
      playerLaneX = (playerLaneX + steerTarget * turnSpeed * dt).clamp(-0.82, 0.82);
    }

    // 3. Forward Motion & Road Curve
    final dz = speedMs * dt;
    roadZ += dz;
    sessionDistanceKm += dz / 180.0;
    wheelRotation += dz * 2.8;
    roadCurve = sin(roadZ * 0.012) * 0.45;

    if (crashShake > 0) {
      crashShake = (crashShake - dt * 3.0).clamp(0.0, 1.0);
    }

    // 4. Rain animation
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

    // 6. Traffic AI & Recycling
    for (var i = 0; i < traffic.length; i++) {
      final v = traffic[i];
      // Slow down at red light
      final nearLight = (v.roadZ - nextLightZ).abs() < 18 && lightState == TrafficLightState.red;
      final effectiveSpeed = nearLight && v.speed > 0 ? 0.5 : v.speed;
      v.roadZ += effectiveSpeed * dt;

      if (v.roadZ < roadZ - 18 || v.roadZ > roadZ + 280) {
        traffic[i] = _createTrafficVehicle(roadZ + 160 + _rng.nextDouble() * 90, v.id);
      }

      // Collision detection
      final zDist = (v.roadZ - roadZ).abs();
      final xDist = (v.laneX - playerLaneX).abs();
      if (zDist < 3.2 && xDist < (v.halfWidth + 0.11) && speedMs > 2.0) {
        speedMs *= 0.28;
        crashShake = 1.0;
        crashesThisRide++;
        // Push apart so we don't double-trigger
        v.roadZ += 6.0;
        onCollision?.call();
      }
    }

    // 7. Recycle Roadside Props
    for (var i = 0; i < props.length; i++) {
      if (props[i].roadZ < roadZ - 10) {
        props[i].roadZ += 280.0;
      }
    }

    // 8. Passenger Mission Lifecycle
    if (activeMission != null) {
      final m = activeMission!;
      if (m.status == MissionStatus.waitingAtRoadside) {
        final distToPickup = m.spawnRoadZ - roadZ;
        if (distToPickup <= 14.0 && distToPickup >= -8.0) {
          speedMs *= 0.25;
          isAccelerating = false;
          activeMission = m.copyWith(status: MissionStatus.requestingPickup);
          onPassengerRequest?.call();
        } else if (distToPickup < -12.0) {
          // Missed passenger, spawn another ahead
          _spawnNextPassenger();
        }
      } else if (m.status == MissionStatus.ridingToDestination) {
        if (challengeTimeRemaining != null) {
          challengeTimeRemaining = (challengeTimeRemaining! - dt).clamp(0.0, 999.0);
        }

        final remMeters = (m.destinationRoadZ - roadZ).clamp(0.0, 9999.0);
        final remKm = remMeters / 180.0;
        activeMission = m.copyWith(remainingDistanceKm: remKm);

        final progress = 1.0 - (remKm / m.totalDistanceKm);
        if (progress > 0.30 && !_spokenTurn) {
          _spokenTurn = true;
          onVoiceMessage?.call('সামনে বামে মোড় নিন।');
        } else if (progress > 0.55 && !_spokenHalfway) {
          _spokenHalfway = true;
          onVoiceMessage?.call('আর ৫০০ মিটার সামনে যান।');
        } else if (remKm <= 0.22 && remKm > 0.02 && !_spokenNearDest) {
          _spokenNearDest = true;
          onVoiceMessage?.call('আপনার গন্তব্য ডান পাশে।');
        } else if (remKm <= 0.01 && !_spokenArrived) {
          _spokenArrived = true;
          speedMs = 0.0;
          isAccelerating = false;
          activeMission = m.copyWith(
            remainingDistanceKm: 0.0,
            status: MissionStatus.arrivedAtDestination,
          );
          onVoiceMessage?.call('আপনি গন্তব্যে পৌঁছে গেছেন।');
          onArrivedAtDestination?.call();
        }
      }
    }

    notifyListeners();
  }
}
