import 'package:flutter/material.dart';
import 'package:rickshaw_game/core/constants/dhaka_locations.dart';
import 'package:rickshaw_game/models/passenger_mission.dart';

class MiniMapPainter extends CustomPainter {
  final DhakaLocation currentLocation;
  final PassengerMission? mission;

  const MiniMapPainter({
    required this.currentLocation,
    required this.mission,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w, h),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFF0A1D16).withValues(alpha: 0.88),
    );

    // Connect Dhaka nodes subtly
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..strokeWidth = 1.2;
    for (var i = 0; i < DhakaLocations.all.length - 1; i++) {
      final a = DhakaLocations.all[i];
      final b = DhakaLocations.all[i + 1];
      canvas.drawLine(
        Offset(a.mapX * w, a.mapY * h),
        Offset(b.mapX * w, b.mapY * h),
        linePaint,
      );
    }

    // Route line if riding
    if (mission != null &&
        mission!.status == MissionStatus.ridingToDestination) {
      canvas.drawLine(
        Offset(currentLocation.mapX * w, currentLocation.mapY * h),
        Offset(mission!.destination.mapX * w, mission!.destination.mapY * h),
        Paint()
          ..color = const Color(0xFFFFB800)
          ..strokeWidth = 2.5,
      );
      canvas.drawCircle(
        Offset(mission!.destination.mapX * w, mission!.destination.mapY * h),
        5,
        Paint()..color = const Color(0xFFF42A41),
      );
    }

    // Player dot
    canvas.drawCircle(
      Offset(currentLocation.mapX * w, currentLocation.mapY * h),
      5.5,
      Paint()..color = const Color(0xFF00E676),
    );
  }

  @override
  bool shouldRepaint(covariant MiniMapPainter oldDelegate) => true;
}
