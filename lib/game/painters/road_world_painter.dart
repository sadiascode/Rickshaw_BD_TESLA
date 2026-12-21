import 'dart:math';
import 'package:flutter/material.dart';
import 'package:rickshaw_game/game/painters/rickshaw_painter.dart';
import 'package:rickshaw_game/game/painters/traffic_painter.dart';
import 'package:rickshaw_game/game/rickshaw_engine.dart';
import 'package:rickshaw_game/models/game_mode.dart';
import 'package:rickshaw_game/models/game_settings.dart';
import 'package:rickshaw_game/models/passenger_mission.dart';
import 'package:rickshaw_game/models/weather_time.dart';

class RoadWorldPainter extends CustomPainter {
  final RickshawEngine engine;
  final TimeOfDayMode timeOfDay;
  final WeatherMode weather;
  final GraphicsQuality graphicsQuality;

  RoadWorldPainter({
    required this.engine,
    required this.timeOfDay,
    required this.weather,
    required this.graphicsQuality,
  }) : super(repaint: engine);

  bool get _isNightOrEvening => timeOfDay != TimeOfDayMode.day;
  bool get _isRainy => weather == WeatherMode.rainy;

  @override
  void paint(Canvas canvas, Size size) {
    if (engine.crashShake > 0.01) {
      final dx = sin(engine.roadZ * 10) * engine.crashShake * 7;
      final dy = cos(engine.roadZ * 12) * engine.crashShake * 5;
      canvas.translate(dx, dy);
    }

    if (engine.cameraMode == CameraViewMode.topDown) {
      _paintTopDown(canvas, size);
      return;
    }

    _paint25DPerspective(canvas, size);
  }

  void _paint25DPerspective(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizonY = h * 0.34;
    final vanishX = w * 0.5 + engine.roadCurve * (w * 0.14);

    // 1. Sky
    final skyColors = switch (timeOfDay) {
      TimeOfDayMode.day => const [Color(0xFF1E88E5), Color(0xFF81D4FA)],
      TimeOfDayMode.evening => const [Color(0xFF4A148C), Color(0xFFFF7043)],
      TimeOfDayMode.night => const [Color(0xFF050B16), Color(0xFF102038)],
    };
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, horizonY),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: skyColors,
        ).createShader(Rect.fromLTWH(0, 0, w, horizonY)),
    );

    // Sun / Moon
    if (timeOfDay == TimeOfDayMode.day) {
      canvas.drawCircle(
        Offset(w * 0.8, h * 0.12),
        24,
        Paint()..color = const Color(0xFFFFEB3B).withValues(alpha: 0.9),
      );
    } else if (timeOfDay == TimeOfDayMode.evening) {
      canvas.drawCircle(
        Offset(w * 0.5, horizonY - 12),
        30,
        Paint()..color = const Color(0xFFFF5722).withValues(alpha: 0.85),
      );
    } else {
      canvas.drawCircle(
        Offset(w * 0.82, h * 0.11),
        18,
        Paint()..color = const Color(0xFFFFF9C4),
      );
    }

    // Distant Dhaka Skyline / Village Trees
    _drawHorizonSilhouette(canvas, w, horizonY);

    // 2. Ground / Shoulder
    final groundColor = engine.currentLocation.isVillage
        ? (timeOfDay == TimeOfDayMode.night
            ? const Color(0xFF102812)
            : const Color(0xFF33691E))
        : (timeOfDay == TimeOfDayMode.night
            ? const Color(0xFF181A18)
            : const Color(0xFF4E4A42));
    canvas.drawRect(
      Rect.fromLTWH(0, horizonY, w, h - horizonY),
      Paint()..color = groundColor,
    );

    // 3. Perspective Road Polygon
    final roadTopHalf = w * 0.055;
    final roadBotHalf = w * 0.48;
    final roadPath = Path()
      ..moveTo(vanishX - roadTopHalf, horizonY)
      ..lineTo(vanishX + roadTopHalf, horizonY)
      ..lineTo(w * 0.5 + roadBotHalf, h)
      ..lineTo(w * 0.5 - roadBotHalf, h)
      ..close();

    final asphaltColor = _isRainy
        ? const Color(0xFF1F272B)
        : (timeOfDay == TimeOfDayMode.night
            ? const Color(0xFF202328)
            : const Color(0xFF34383E));
    canvas.drawPath(roadPath, Paint()..color = asphaltColor);

    // Red & White Dhaka Curbs + Dashed Lane Dividers (strip projection)
    final strips = graphicsQuality == GraphicsQuality.low ? 18 : 28;
    for (var i = 0; i < strips; i++) {
      final t0 = i / strips;
      final t1 = (i + 1) / strips;
      final p0 = t0 * t0; // perspective foreshortening
      final p1 = t1 * t1;

      final y0 = horizonY + (h - horizonY) * p0;
      final y1 = horizonY + (h - horizonY) * p1;
      final cx0 = vanishX + (w * 0.5 - vanishX) * p0;
      final cx1 = vanishX + (w * 0.5 - vanishX) * p1;
      final hw0 = roadTopHalf + (roadBotHalf - roadTopHalf) * p0;
      final hw1 = roadTopHalf + (roadBotHalf - roadTopHalf) * p1;

      final worldBand = ((engine.roadZ * 0.18 + i) % 2).floor() == 0;
      final curbColor = worldBand ? const Color(0xFFD32F2F) : Colors.white70;

      // Left curb
      canvas.drawLine(
        Offset(cx0 - hw0, y0),
        Offset(cx1 - hw1, y1),
        Paint()
          ..color = curbColor
          ..strokeWidth = 3 + p1 * 5,
      );
      // Right curb
      canvas.drawLine(
        Offset(cx0 + hw0, y0),
        Offset(cx1 + hw1, y1),
        Paint()
          ..color = curbColor
          ..strokeWidth = 3 + p1 * 5,
      );

      // Center dashed divider
      if (worldBand) {
        canvas.drawLine(
          Offset(cx0, y0),
          Offset(cx1, y1),
          Paint()
            ..color = const Color(0xFFFFD54F).withValues(alpha: 0.75)
            ..strokeWidth = 1.5 + p1 * 3.5,
        );
      }

      // Waterlogged puddles when raining
      if (_isRainy && i % 5 == 0 && graphicsQuality != GraphicsQuality.low) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cx0 + hw0 * (i.isEven ? 0.35 : -0.35), (y0 + y1) / 2),
            width: hw0 * 0.45,
            height: (y1 - y0) * 0.65,
          ),
          Paint()..color = const Color(0xFF81D4FA).withValues(alpha: 0.22),
        );
      }
    }

    // 4. Collect & Sort Depth-Projected Entities (Props, Traffic, Traffic Light, Passenger)
    // Helper to project roadZ & laneX -> screen (x, y, scale)
    ({Offset pos, double scale})? project(double targetZ, double laneX) {
      final dz = targetZ - engine.roadZ;
      if (dz < -2.0 || dz > 160.0) return null;
      final norm = (dz / 160.0).clamp(0.0, 1.0);
      final p = pow(1.0 - norm, 2.2).toDouble(); // 0 at horizon, 1 at bottom
      final y = horizonY + (h - horizonY) * (0.04 + 0.90 * p);
      final cx = vanishX + (w * 0.5 - vanishX) * p;
      final hw = roadTopHalf + (roadBotHalf - roadTopHalf) * p;
      final x = cx + laneX * hw;
      final scale = 0.14 + 0.95 * p;
      return (pos: Offset(x, y), scale: scale);
    }

    // Draw Roadside Props (far to near)
    final visibleProps = engine.props
        .where((pr) => pr.roadZ > engine.roadZ && pr.roadZ < engine.roadZ + 155)
        .toList()
      ..sort((a, b) => b.roadZ.compareTo(a.roadZ));

    for (final pr in visibleProps) {
      final proj = project(pr.roadZ, pr.isLeft ? -1.28 : 1.28);
      if (proj == null) continue;
      _drawRoadsideProp(canvas, proj.pos, proj.scale, pr);
    }

    // Draw Traffic Light if ahead
    final lightProj = project(engine.nextLightZ, 1.05);
    if (lightProj != null) {
      _drawTrafficLight(canvas, lightProj.pos, lightProj.scale, engine.lightState);
    }

    // Draw Roadside Passenger Pickup Indicator or Destination Marker
    final mission = engine.activeMission;
    if (mission != null) {
      if (mission.status == MissionStatus.waitingAtRoadside) {
        final pProj = project(mission.spawnRoadZ, mission.spawnLaneX);
        if (pProj != null) {
          _drawPickupBeacon(canvas, pProj.pos, pProj.scale, mission.passengerName);
        }
      } else if (mission.status == MissionStatus.ridingToDestination ||
          mission.status == MissionStatus.arrivedAtDestination) {
        final dProj = project(mission.destinationRoadZ, 0.72);
        if (dProj != null) {
          _drawDestinationMarker(
            canvas,
            dProj.pos,
            dProj.scale,
            mission.destination.nameBn,
          );
        }
      }
    }

    // Draw Traffic Vehicles (far to near)
    final visibleTraffic = engine.traffic
        .where((v) => v.roadZ > engine.roadZ - 1 && v.roadZ < engine.roadZ + 155)
        .toList()
      ..sort((a, b) => b.roadZ.compareTo(a.roadZ));

    for (final v in visibleTraffic) {
      final proj = project(v.roadZ, v.laneX);
      if (proj == null) continue;
      TrafficRenderer.drawVehicle(
        canvas,
        proj.pos,
        proj.scale,
        v,
        isNightOrEvening: _isNightOrEvening,
      );
    }

    // 5. Player Rickshaw (Behind-the-rickshaw 2.5D camera!)
    final playerX = w * 0.5 + engine.playerLaneX * (roadBotHalf * 0.85);
    final playerY = h * 0.82;
    final hasPassenger = mission != null &&
        (mission.status == MissionStatus.ridingToDestination ||
            mission.status == MissionStatus.arrivedAtDestination);

    RickshawRenderer.drawBehindView(
      canvas,
      Offset(playerX, playerY),
      1.15,
      engine.rickshawConfig,
      wheelRotation: engine.wheelRotation,
      steerVisual: engine.steerVisual,
      hasPassenger: hasPassenger,
      isNightOrEvening: _isNightOrEvening,
    );

    // 6. Rain Overlay
    if (_isRainy) {
      final rainPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.38)
        ..strokeWidth = 1.4;
      final count = graphicsQuality == GraphicsQuality.low
          ? 25
          : engine.rainDrops.length;
      for (var i = 0; i < count; i++) {
        final r = engine.rainDrops[i];
        final rx = r.x * w;
        final ry = r.y * h;
        canvas.drawLine(
          Offset(rx, ry),
          Offset(rx - 4, ry + r.length),
          rainPaint,
        );
      }
    }
  }

  void _paintTopDown(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF263829),
    );
    // Road
    final roadLeft = w * 0.14;
    final roadWidth = w * 0.72;
    canvas.drawRect(
      Rect.fromLTWH(roadLeft, 0, roadWidth, h),
      Paint()..color = const Color(0xFF34383E),
    );

    // Moving lane dashes
    final offset = (engine.roadZ * 14) % 60;
    for (var y = -60.0 + offset; y < h; y += 60) {
      canvas.drawRect(
        Rect.fromLTWH(w * 0.5 - 3, y, 6, 32),
        Paint()..color = const Color(0xFFFFD54F),
      );
    }

    // Traffic
    for (final v in engine.traffic) {
      final dz = v.roadZ - engine.roadZ;
      if (dz < -10 || dz > 45) continue;
      final sy = h * 0.75 - dz * 12;
      final sx = w * 0.5 + v.laneX * (roadWidth * 0.44);
      TrafficRenderer.drawVehicle(
        canvas,
        Offset(sx, sy),
        0.55,
        v,
        isNightOrEvening: _isNightOrEvening,
      );
    }

    // Player Rickshaw
    final px = w * 0.5 + engine.playerLaneX * (roadWidth * 0.44);
    final py = h * 0.76;
    final hasPassenger = engine.activeMission?.status ==
            MissionStatus.ridingToDestination ||
        engine.activeMission?.status == MissionStatus.arrivedAtDestination;
    RickshawRenderer.drawTopDown(
      canvas,
      Offset(px, py),
      1.05,
      engine.rickshawConfig,
      steerVisual: engine.steerVisual,
      hasPassenger: hasPassenger,
    );
  }

  void _drawHorizonSilhouette(Canvas canvas, double w, double horizonY) {
    final color = timeOfDay == TimeOfDayMode.night
        ? const Color(0xFF0A141E)
        : const Color(0xFF1F3B2E);
    final paint = Paint()..color = color;
    for (var i = 0; i < 12; i++) {
      final bx = i * (w / 11);
      final bh = engine.currentLocation.isVillage
          ? 16.0 + (i % 3) * 8.0
          : 22.0 + (i % 4) * 14.0;
      canvas.drawRect(
        Rect.fromLTWH(bx, horizonY - bh, w / 11 + 2, bh),
        paint,
      );
    }
  }

  void _drawRoadsideProp(
    Canvas canvas,
    Offset pos,
    double scale,
    RoadsideProp prop,
  ) {
    if (scale < 0.16) return;
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(scale);

    if (prop.kind == 4) {
      // Tree
      canvas.drawRect(
        const Rect.fromLTWH(-5, -36, 10, 36),
        Paint()..color = const Color(0xFF5D4037),
      );
      canvas.drawCircle(
        const Offset(0, -48),
        24,
        Paint()..color = const Color(0xFF2E7D32),
      );
    } else {
      // Shop / Tea Stall / Bangla Signboard
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-34, -56, 68, 56),
          const Radius.circular(6),
        ),
        Paint()..color = prop.color,
      );
      // Tin roof
      canvas.drawRect(
        const Rect.fromLTWH(-38, -62, 76, 10),
        Paint()..color = const Color(0xFF37474F),
      );
      // Bangla Signboard
      if (graphicsQuality != GraphicsQuality.low) {
        canvas.drawRect(
          const Rect.fromLTWH(-30, -50, 60, 18),
          Paint()..color = _isNightOrEvening ? const Color(0xFFFFF59D) : Colors.white,
        );
        final tp = TextPainter(
          text: TextSpan(
            text: prop.labelBn,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 8.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          maxLines: 1,
          ellipsis: '...',
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: 56);
        tp.paint(canvas, Offset(-tp.width / 2, -46));
      }
    }
    canvas.restore();
  }

  void _drawTrafficLight(
    Canvas canvas,
    Offset pos,
    double scale,
    TrafficLightState state,
  ) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(scale);
    canvas.drawRect(
      const Rect.fromLTWH(-3, -76, 6, 76),
      Paint()..color = Colors.grey.shade700,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-12, -88, 24, 44),
        const Radius.circular(5),
      ),
      Paint()..color = Colors.black,
    );
    canvas.drawCircle(
      const Offset(0, -78),
      5,
      Paint()
        ..color = state == TrafficLightState.red
            ? Colors.redAccent
            : Colors.red.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      const Offset(0, -66),
      5,
      Paint()
        ..color = state == TrafficLightState.yellow
            ? Colors.amber
            : Colors.amber.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      const Offset(0, -54),
      5,
      Paint()
        ..color = state == TrafficLightState.green
            ? Colors.greenAccent
            : Colors.green.withValues(alpha: 0.25),
    );
    canvas.restore();
  }

  void _drawPickupBeacon(
    Canvas canvas,
    Offset pos,
    double scale,
    String name,
  ) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(scale);
    // Glowing green pickup ring
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 52, height: 18),
      Paint()
        ..color = const Color(0xFF00E676).withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    // Waiting passenger
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-9, -34, 18, 28),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFFFB800),
    );
    canvas.drawCircle(
      const Offset(0, -42),
      8,
      Paint()..color = const Color(0xFFD7A87E),
    );
    canvas.restore();
  }

  void _drawDestinationMarker(
    Canvas canvas,
    Offset pos,
    double scale,
    String destNameBn,
  ) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(scale);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 64, height: 22),
      Paint()
        ..color = const Color(0xFFF42A41).withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    canvas.drawRect(
      const Rect.fromLTWH(-3, -64, 6, 64),
      Paint()..color = const Color(0xFFFFB800),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-38, -82, 76, 22),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFF42A41),
    );
    final tp = TextPainter(
      text: TextSpan(
        text: destNameBn,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 70);
    tp.paint(canvas, Offset(-tp.width / 2, -77));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant RoadWorldPainter oldDelegate) => true;
}
