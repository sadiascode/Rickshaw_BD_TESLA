import 'package:rickshaw_game/core/constants/dhaka_locations.dart';

enum MissionStatus {
  waitingAtRoadside,
  requestingPickup,
  ridingToDestination,
  arrivedAtDestination,
}

class PassengerMission {
  final String id;
  final String passengerName;
  final DhakaLocation pickup;
  final DhakaLocation destination;
  final double totalDistanceKm;
  final double remainingDistanceKm;
  final int estimatedFare;
  final int bonusPotential;
  final double spawnRoadZ;
  final double spawnLaneX; // -1 (left) or 1 (right)
  final double destinationRoadZ;
  final double? timeLimitSeconds; // Used in Challenge mode
  final MissionStatus status;
  final String greetingBn;

  const PassengerMission({
    required this.id,
    required this.passengerName,
    required this.pickup,
    required this.destination,
    required this.totalDistanceKm,
    required this.remainingDistanceKm,
    required this.estimatedFare,
    required this.bonusPotential,
    required this.spawnRoadZ,
    required this.spawnLaneX,
    required this.destinationRoadZ,
    this.timeLimitSeconds,
    this.status = MissionStatus.waitingAtRoadside,
    required this.greetingBn,
  });

  int get estimatedMinutes =>
      (remainingDistanceKm * 3.0).clamp(1, 25).round();

  PassengerMission copyWith({
    double? remainingDistanceKm,
    MissionStatus? status,
    int? estimatedFare,
  }) {
    return PassengerMission(
      id: id,
      passengerName: passengerName,
      pickup: pickup,
      destination: destination,
      totalDistanceKm: totalDistanceKm,
      remainingDistanceKm: remainingDistanceKm ?? this.remainingDistanceKm,
      estimatedFare: estimatedFare ?? this.estimatedFare,
      bonusPotential: bonusPotential,
      spawnRoadZ: spawnRoadZ,
      spawnLaneX: spawnLaneX,
      destinationRoadZ: destinationRoadZ,
      timeLimitSeconds: timeLimitSeconds,
      status: status ?? this.status,
      greetingBn: greetingBn,
    );
  }
}
