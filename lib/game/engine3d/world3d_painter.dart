import 'dart:math';
import 'package:flutter/material.dart';
import 'package:rickshaw_game/game/engine3d/camera3d.dart';
import 'package:rickshaw_game/game/engine3d/mesh3d.dart';
import 'package:rickshaw_game/game/painters/rickshaw_painter.dart';
import 'package:rickshaw_game/game/painters/traffic_painter.dart';
import 'package:rickshaw_game/game/rickshaw_engine.dart';
import 'package:rickshaw_game/game/road/road_segment.dart';
import 'package:rickshaw_game/models/game_mode.dart';
import 'package:rickshaw_game/models/game_settings.dart';
import 'package:rickshaw_game/models/passenger_mission.dart';
import 'package:rickshaw_game/models/traffic_vehicle.dart';
import 'package:rickshaw_game/models/weather_time.dart';
import 'package:vector_math/vector_math_64.dart' as vm;

class World3DPainter extends CustomPainter {
  final RickshawEngine engine;
  final TimeOfDayMode timeOfDay;
  final WeatherMode weather;
  final GraphicsQuality graphicsQuality;

  final Camera3D _cam = Camera3D();

  World3DPainter({
    required this.engine,
    required this.timeOfDay,
    required this.weather,
    required this.graphicsQuality,
  }) : super(repaint: engine);

  bool get _isNightOrEvening =>
      timeOfDay == TimeOfDayMode.evening || timeOfDay == TimeOfDayMode.night;
  bool get _isRainy => weather == WeatherMode.rainy;

  Color get _fogColor => switch (timeOfDay) {
        TimeOfDayMode.morning => const Color(0xFFD7E8F5),
        TimeOfDayMode.day => const Color(0xFFB3E5FC),
        TimeOfDayMode.evening => const Color(0xFFE68A6B),
        TimeOfDayMode.night => const Color(0xFF0A1424),
      };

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

    _paint3DWorld(canvas, size);
  }

  void _paint3DWorld(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Sky & Horizon Fog
    final skyColors = switch (timeOfDay) {
      TimeOfDayMode.morning => const [
          Color(0xFF4FC3F7),
          Color(0xFFFFE0B2),
          Color(0xFFD7E8F5),
        ],
      TimeOfDayMode.day => const [
          Color(0xFF1976D2),
          Color(0xFF64B5F6),
          Color(0xFFB3E5FC),
        ],
      TimeOfDayMode.evening => const [
          Color(0xFF28104E),
          Color(0xFFD84315),
          Color(0xFFE68A6B),
        ],
      TimeOfDayMode.night => const [
          Color(0xFF030712),
          Color(0xFF0A1424),
          Color(0xFF16243B),
        ],
    };
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.56),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: skyColors,
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.56)),
    );

    // Sun / Moon
    final celestialColor = switch (timeOfDay) {
      TimeOfDayMode.morning => const Color(0xFFFFF176),
      TimeOfDayMode.day => const Color(0xFFFFF59D),
      TimeOfDayMode.evening => const Color(0xFFFF5722),
      TimeOfDayMode.night => const Color(0xFFFFF9C4),
    };
    canvas.drawCircle(
      Offset(w * 0.80, h * 0.14),
      timeOfDay == TimeOfDayMode.night ? 16 : 24,
      Paint()..color = celestialColor.withValues(alpha: 0.9),
    );

    // Ground plane below horizon
    final groundBase = engine.currentLocation.isVillage
        ? (timeOfDay == TimeOfDayMode.night
            ? const Color(0xFF0C1C0E)
            : const Color(0xFF335C22))
        : (timeOfDay == TimeOfDayMode.night
            ? const Color(0xFF121518)
            : const Color(0xFF3F3D39));
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.45, w, h * 0.55),
      Paint()..color = groundBase,
    );

    // 2. Build 3D Road Spine & Set Camera
    const stepMeters = 6.0;
    const maxDrawDist = 156.0;
    final steps = graphicsQuality == GraphicsQuality.low ? 18 : 26;

    // Sample 3D road centerline ahead of engine.roadZ
    final roadPoints = <({double z, vm.Vector3 center, double halfW, RoadSegment seg})>[];
    double xAcc = 0.0;
    double dxAcc = 0.0;

    for (var i = 0; i <= steps; i++) {
      final z = engine.roadZ - 6.0 + i * stepMeters;
      final seg = engine.roadNetwork.segmentAt(max(0.0, z));
      dxAcc += seg.curvature * 0.42;
      xAcc += dxAcc * 0.48;
      final yElev = seg.elevation * 1.4;
      final halfW = 5.6 * seg.widthFactor;
      roadPoints.add((
        z: z,
        center: vm.Vector3(xAcc, yElev, z),
        halfW: halfW,
        seg: seg,
      ));
    }

    // Player 3D world position on the road
    final playerHalfW = roadPoints[1].halfW;
    final playerPos = vm.Vector3(
      roadPoints[1].center.x + engine.playerLaneX * (playerHalfW * 0.85),
      roadPoints[1].center.y,
      engine.roadZ,
    );
    final playerYaw = engine.playerHeadingOffset * 0.35;

    if (engine.cameraMode == CameraViewMode.firstPerson3D) {
      _cam.updateFirstPerson(targetPos: playerPos, targetYaw: playerYaw);
    } else {
      // Snap camera smoothly behind player
      _cam.position.setValues(
        (playerPos.x - sin(playerYaw) * 5.6)
            .clamp(-playerHalfW * 1.1, playerHalfW * 1.1),
        playerPos.y + 3.05,
        playerPos.z - 5.6,
      );
      _cam.yaw = playerYaw * 0.65;
      _cam.pitch = -0.15;
    }

    final asphaltBase = _isRainy
        ? const Color(0xFF1C252B)
        : (timeOfDay == TimeOfDayMode.night
            ? const Color(0xFF1A1E24)
            : const Color(0xFF30343A));

    // 3. Draw 3D Road Quads, Sidewalks, Curbs, Crosswalks, Puddles (far to near)
    for (var i = roadPoints.length - 2; i >= 0; i--) {
      final near = roadPoints[i];
      final far = roadPoints[i + 1];
      final depth = (near.z - _cam.position.z).abs();

      // Sidewalks (left & right)
      final swExtra = 1.6;
      final swColor = Mesh3D.applyLightingAndFog(
        base: timeOfDay == TimeOfDayMode.night
            ? const Color(0xFF25282D)
            : const Color(0xFF6E6A63),
        shade: 0.95,
        depth: depth,
        fogColor: _fogColor,
      );
      Mesh3D.drawQuad3D(canvas, _cam, size, [
        vm.Vector3(near.center.x - near.halfW - swExtra, near.center.y + 0.05, near.z),
        vm.Vector3(near.center.x - near.halfW, near.center.y + 0.05, near.z),
        vm.Vector3(far.center.x - far.halfW, far.center.y + 0.05, far.z),
        vm.Vector3(far.center.x - far.halfW - swExtra, far.center.y + 0.05, far.z),
      ], swColor);
      Mesh3D.drawQuad3D(canvas, _cam, size, [
        vm.Vector3(near.center.x + near.halfW, near.center.y + 0.05, near.z),
        vm.Vector3(near.center.x + near.halfW + swExtra, near.center.y + 0.05, near.z),
        vm.Vector3(far.center.x + far.halfW + swExtra, far.center.y + 0.05, far.z),
        vm.Vector3(far.center.x + far.halfW, far.center.y + 0.05, far.z),
      ], swColor);

      // Intersections (branching 3D side roads)
      if (near.seg.intersection != IntersectionType.none) {
        final branchColor = Mesh3D.applyLightingAndFog(
          base: asphaltBase,
          shade: 0.95,
          depth: depth,
          fogColor: _fogColor,
        );
        if (near.seg.intersection == IntersectionType.leftBranch ||
            near.seg.intersection == IntersectionType.fourWay ||
            near.seg.intersection == IntersectionType.roundabout) {
          Mesh3D.drawQuad3D(canvas, _cam, size, [
            vm.Vector3(near.center.x - 28, near.center.y, near.z),
            vm.Vector3(near.center.x - near.halfW, near.center.y, near.z),
            vm.Vector3(far.center.x - far.halfW, far.center.y, far.z),
            vm.Vector3(far.center.x - 28, far.center.y, far.z),
          ], branchColor);
        }
        if (near.seg.intersection == IntersectionType.rightBranch ||
            near.seg.intersection == IntersectionType.fourWay ||
            near.seg.intersection == IntersectionType.roundabout) {
          Mesh3D.drawQuad3D(canvas, _cam, size, [
            vm.Vector3(near.center.x + near.halfW, near.center.y, near.z),
            vm.Vector3(near.center.x + 28, near.center.y, near.z),
            vm.Vector3(far.center.x + 28, far.center.y, far.z),
            vm.Vector3(far.center.x + far.halfW, far.center.y, far.z),
          ], branchColor);
        }
      }

      // Main Asphalt Road Quad
      final bandEven = near.seg.index.isEven;
      final roadColor = Mesh3D.applyLightingAndFog(
        base: bandEven
            ? asphaltBase
            : Color.lerp(asphaltBase, Colors.black, 0.08)!,
        shade: 1.0,
        depth: depth,
        fogColor: _fogColor,
      );
      Mesh3D.drawQuad3D(canvas, _cam, size, [
        vm.Vector3(near.center.x - near.halfW, near.center.y, near.z),
        vm.Vector3(near.center.x + near.halfW, near.center.y, near.z),
        vm.Vector3(far.center.x + far.halfW, far.center.y, far.z),
        vm.Vector3(far.center.x - far.halfW, far.center.y, far.z),
      ], roadColor);

      // Center Yellow Divider
      if (bandEven) {
        final divColor = Mesh3D.applyLightingAndFog(
          base: const Color(0xFFFFD54F),
          shade: 1.0,
          depth: depth,
          fogColor: _fogColor,
        );
        Mesh3D.drawQuad3D(canvas, _cam, size, [
          vm.Vector3(near.center.x - 0.12, near.center.y + 0.02, near.z),
          vm.Vector3(near.center.x + 0.12, near.center.y + 0.02, near.z),
          vm.Vector3(far.center.x + 0.12, far.center.y + 0.02, far.z),
          vm.Vector3(far.center.x - 0.12, far.center.y + 0.02, far.z),
        ], divColor);
      }

      // Zebra Crosswalk
      if (near.seg.hasCrosswalk && depth < 90) {
        for (var s = -3; s <= 3; s++) {
          final sx = near.center.x + s * (near.halfW * 0.24);
          Mesh3D.drawQuad3D(canvas, _cam, size, [
            vm.Vector3(sx - 0.25, near.center.y + 0.03, near.z + 0.5),
            vm.Vector3(sx + 0.25, near.center.y + 0.03, near.z + 0.5),
            vm.Vector3(sx + 0.25, near.center.y + 0.03, near.z + 2.8),
            vm.Vector3(sx - 0.25, near.center.y + 0.03, near.z + 2.8),
          ], Colors.white.withValues(alpha: 0.72));
        }
      }

      // Wet Road Reflections in Rain
      if (_isRainy && bandEven && graphicsQuality != GraphicsQuality.low) {
        Mesh3D.drawQuad3D(canvas, _cam, size, [
          vm.Vector3(near.center.x - near.halfW * 0.4, near.center.y + 0.02, near.z),
          vm.Vector3(near.center.x + near.halfW * 0.4, near.center.y + 0.02, near.z),
          vm.Vector3(far.center.x + far.halfW * 0.4, far.center.y + 0.02, far.z),
          vm.Vector3(far.center.x - far.halfW * 0.4, far.center.y + 0.02, far.z),
        ], const Color(0xFF81D4FA).withValues(alpha: 0.16));
      }

      // 3D Electric Poles & Sagging Wires
      if (near.seg.index % 4 == 0 &&
          depth < 110 &&
          graphicsQuality != GraphicsQuality.low) {
        Mesh3D.drawBox3D(
          canvas,
          _cam,
          size,
          baseCenter: vm.Vector3(
            near.center.x - near.halfW - 0.8,
            near.center.y,
            near.z,
          ),
          width: 0.22,
          height: 5.8,
          depthLen: 0.22,
          baseColor: const Color(0xFF263238),
          fogColor: _fogColor,
        );
        final pL = _cam.project(
          vm.Vector3(near.center.x - near.halfW - 0.8, near.center.y + 5.6, near.z),
          size,
        );
        final pR = _cam.project(
          vm.Vector3(near.center.x + near.halfW + 0.8, near.center.y + 5.6, near.z),
          size,
        );
        if (pL != null && pR != null) {
          final midX = (pL.screen.dx + pR.screen.dx) * 0.5;
          final midY = (pL.screen.dy + pR.screen.dy) * 0.5 + 14 * pL.scale;
          final wire = Path()
            ..moveTo(pL.screen.dx, pL.screen.dy)
            ..quadraticBezierTo(midX, midY, pR.screen.dx, pR.screen.dy);
          canvas.drawPath(
            wire,
            Paint()
              ..color = Colors.black.withValues(alpha: 0.5)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.1,
          );
        }
      }
    }

    // Helper to get road center X/Y at any world Z
    ({double x, double y, double halfW}) roadAtZ(double targetZ) {
      for (var i = 0; i < roadPoints.length - 1; i++) {
        final a = roadPoints[i];
        final b = roadPoints[i + 1];
        if (targetZ >= a.z && targetZ <= b.z) {
          final f = ((targetZ - a.z) / (b.z - a.z)).clamp(0.0, 1.0);
          return (
            x: a.center.x + (b.center.x - a.center.x) * f,
            y: a.center.y + (b.center.y - a.center.y) * f,
            halfW: a.halfW + (b.halfW - a.halfW) * f,
          );
        }
      }
      return (x: 0.0, y: 0.0, halfW: 5.5);
    }

    // 4. Draw 3D Buildings, Mosques & Trees (far to near, occlusion culled)
    final visibleProps = engine.props
        .where((pr) =>
            pr.roadZ > engine.roadZ - 2 && pr.roadZ < engine.roadZ + maxDrawDist)
        .toList()
      ..sort((a, b) => b.roadZ.compareTo(a.roadZ));

    for (final pr in visibleProps) {
      final rc = roadAtZ(pr.roadZ);
      final sideSign = pr.isLeft ? -1.0 : 1.0;
      final bx = rc.x + sideSign * (rc.halfW + 4.4);
      final base = vm.Vector3(bx, rc.y, pr.roadZ);

      if (pr.kind == 4) {
        Mesh3D.drawTree3D(
          canvas,
          _cam,
          size,
          baseCenter: base,
          fogColor: _fogColor,
          isNight: _isNightOrEvening,
        );
      } else if (pr.kind == 5 && !engine.currentLocation.isVillage) {
        Mesh3D.drawMosque3D(
          canvas,
          _cam,
          size,
          baseCenter: base,
          fogColor: _fogColor,
        );
      } else {
        final locId = engine.currentLocation.id;
        final facade = locId == 'old_dhaka'
            ? const Color(0xFF7B3F2E)
            : (locId == 'dhanmondi'
                ? const Color(0xFF607D8B)
                : (locId == 'new_market'
                    ? const Color(0xFF6D4C41)
                    : pr.color));
        final bHeight = 4.2 + pr.stories * 2.2;
        Mesh3D.drawBox3D(
          canvas,
          _cam,
          size,
          baseCenter: base,
          width: 5.4,
          height: bHeight,
          depthLen: 6.2,
          baseColor: facade,
          fogColor: _fogColor,
          drawShadow: true,
        );

        // LOD: Draw Bangla signboard only within 85m
        final signProj = _cam.project(
          vm.Vector3(bx - sideSign * 2.6, rc.y + 3.0, pr.roadZ - 1.5),
          size,
        );
        if (signProj != null &&
            signProj.depth < 85 &&
            graphicsQuality != GraphicsQuality.low) {
          final sw = (3.4 * signProj.scale).clamp(24.0, 96.0);
          final sh = (0.95 * signProj.scale).clamp(10.0, 24.0);
          canvas.drawRect(
            Rect.fromCenter(
              center: signProj.screen,
              width: sw,
              height: sh,
            ),
            Paint()
              ..color = _isNightOrEvening
                  ? const Color(0xFFFFF59D)
                  : Colors.white,
          );
          if (sw > 38) {
            final tp = TextPainter(
              text: TextSpan(
                text: pr.labelBn,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: (sh * 0.52).clamp(6.0, 11.0),
                  fontWeight: FontWeight.bold,
                ),
              ),
              maxLines: 1,
              ellipsis: '...',
              textDirection: TextDirection.ltr,
            )..layout(maxWidth: sw - 4);
            tp.paint(
              canvas,
              Offset(
                signProj.screen.dx - tp.width / 2,
                signProj.screen.dy - tp.height / 2,
              ),
            );
          }
        }
      }
    }

    // 5. Passenger Pickup / Destination Marker
    final mission = engine.activeMission;
    if (mission != null) {
      if (mission.status == MissionStatus.waitingAtRoadside) {
        final rc = roadAtZ(mission.spawnRoadZ);
        final px = rc.x + mission.spawnLaneX * rc.halfW;
        Mesh3D.drawBox3D(
          canvas,
          _cam,
          size,
          baseCenter: vm.Vector3(px, rc.y, mission.spawnRoadZ),
          width: 0.55,
          height: 1.65,
          depthLen: 0.45,
          baseColor: const Color(0xFFFFB800),
          fogColor: _fogColor,
          drawShadow: true,
        );
      } else if (mission.status == MissionStatus.ridingToDestination ||
          mission.status == MissionStatus.arrivedAtDestination) {
        final rc = roadAtZ(mission.destinationRoadZ);
        final dx = rc.x + 0.72 * rc.halfW;
        Mesh3D.drawBox3D(
          canvas,
          _cam,
          size,
          baseCenter: vm.Vector3(dx, rc.y, mission.destinationRoadZ),
          width: 1.2,
          height: 3.8,
          depthLen: 1.2,
          baseColor: const Color(0xFFF42A41),
          fogColor: _fogColor,
          drawShadow: true,
        );
      }
    }

    // 6. Draw 3D Traffic Vehicles (Truck, Van, Bus, CNG, Car, Motorcycle, Rickshaw, Pedestrians)
    final visibleTraffic = engine.traffic
        .where((v) =>
            v.roadZ > engine.roadZ - 2 && v.roadZ < engine.roadZ + maxDrawDist)
        .toList()
      ..sort((a, b) => b.roadZ.compareTo(a.roadZ));

    for (final v in visibleTraffic) {
      final rc = roadAtZ(v.roadZ);
      final vx = rc.x + v.laneX * rc.halfW;
      final vPos = vm.Vector3(vx, rc.y, v.roadZ);
      _drawTraffic3D(canvas, size, v, vPos);
    }

    // 7. Player Rickshaw (3D Third-Person Follow or First-Person Handlebar)
    final hasPassenger = mission != null &&
        (mission.status == MissionStatus.ridingToDestination ||
            mission.status == MissionStatus.arrivedAtDestination);

    if (engine.cameraMode == CameraViewMode.chase3D) {
      final pProj = _cam.project(playerPos, size);
      if (pProj != null) {
        RickshawRenderer.drawBehindView(
          canvas,
          Offset(pProj.screen.dx, pProj.screen.dy - 14),
          (pProj.scale * 0.015).clamp(0.85, 1.35),
          engine.rickshawConfig,
          wheelRotation: engine.wheelRotation,
          steerVisual: engine.steerVisual,
          suspensionBounce: engine.suspensionBounce,
          hasPassenger: hasPassenger,
          isNightOrEvening: _isNightOrEvening,
        );
      }
    } else {
      // First-Person Handlebar & Bell overlay at bottom center
      canvas.drawLine(
        Offset(w * 0.32, h * 0.88),
        Offset(w * 0.68, h * 0.88),
        Paint()
          ..color = const Color(0xFFB0BEC5)
          ..strokeWidth = 7,
      );
      canvas.drawCircle(
        Offset(w * 0.62, h * 0.87),
        12,
        Paint()..color = const Color(0xFFFFB800),
      );
    }

    // 8. Rain Overlay
    if (_isRainy) {
      final rainPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.36)
        ..strokeWidth = 1.3;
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

  void _drawTraffic3D(
    Canvas canvas,
    Size size,
    TrafficVehicle v,
    vm.Vector3 vPos,
  ) {
    switch (v.type) {
      case TrafficType.localBus:
        Mesh3D.drawBox3D(
          canvas,
          _cam,
          size,
          baseCenter: vPos,
          width: 2.3,
          height: 3.0,
          depthLen: 7.2,
          baseColor: v.primaryColor,
          fogColor: _fogColor,
          drawShadow: true,
        );
        break;
      case TrafficType.truck:
        Mesh3D.drawBox3D(
          canvas,
          _cam,
          size,
          baseCenter: vPos,
          width: 2.4,
          height: 2.8,
          depthLen: 6.4,
          baseColor: const Color(0xFF1565C0),
          fogColor: _fogColor,
          drawShadow: true,
        );
        break;
      case TrafficType.van:
        Mesh3D.drawBox3D(
          canvas,
          _cam,
          size,
          baseCenter: vPos,
          width: 1.85,
          height: 2.1,
          depthLen: 4.5,
          baseColor: const Color(0xFFECEFF1),
          fogColor: _fogColor,
          drawShadow: true,
        );
        break;
      case TrafficType.cngAuto:
        Mesh3D.drawBox3D(
          canvas,
          _cam,
          size,
          baseCenter: vPos,
          width: 1.35,
          height: 1.65,
          depthLen: 2.6,
          baseColor: v.primaryColor,
          fogColor: _fogColor,
          drawShadow: true,
        );
        Mesh3D.drawBox3D(
          canvas,
          _cam,
          size,
          baseCenter: vm.Vector3(vPos.x, vPos.y + 1.65, vPos.z),
          width: 1.25,
          height: 0.25,
          depthLen: 2.3,
          baseColor: v.accentColor,
          fogColor: _fogColor,
        );
        break;
      case TrafficType.car:
        Mesh3D.drawBox3D(
          canvas,
          _cam,
          size,
          baseCenter: vPos,
          width: 1.8,
          height: 1.0,
          depthLen: 4.2,
          baseColor: v.primaryColor,
          fogColor: _fogColor,
          drawShadow: true,
        );
        Mesh3D.drawBox3D(
          canvas,
          _cam,
          size,
          baseCenter: vm.Vector3(vPos.x, vPos.y + 1.0, vPos.z),
          width: 1.5,
          height: 0.65,
          depthLen: 2.2,
          baseColor: const Color(0xFF263238),
          fogColor: _fogColor,
        );
        break;
      case TrafficType.motorcycle:
        Mesh3D.drawBox3D(
          canvas,
          _cam,
          size,
          baseCenter: vPos,
          width: 0.65,
          height: 1.35,
          depthLen: 1.8,
          baseColor: v.primaryColor,
          fogColor: _fogColor,
          drawShadow: true,
        );
        break;
      case TrafficType.otherRickshaw:
        Mesh3D.drawBox3D(
          canvas,
          _cam,
          size,
          baseCenter: vPos,
          width: 1.15,
          height: 1.55,
          depthLen: 2.2,
          baseColor: v.primaryColor,
          fogColor: _fogColor,
          drawShadow: true,
        );
        break;
      case TrafficType.pedestrian:
        Mesh3D.drawBox3D(
          canvas,
          _cam,
          size,
          baseCenter: vPos,
          width: 0.45,
          height: 1.65,
          depthLen: 0.4,
          baseColor: v.primaryColor,
          fogColor: _fogColor,
          drawShadow: true,
        );
        break;
    }
  }

  void _paintTopDown(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF263829),
    );
    final roadLeft = w * 0.14;
    final roadWidth = w * 0.72;
    canvas.drawRect(
      Rect.fromLTWH(roadLeft, 0, roadWidth, h),
      Paint()..color = const Color(0xFF34383E),
    );
    final offset = (engine.roadZ * 14) % 60;
    for (var y = -60.0 + offset; y < h; y += 60) {
      canvas.drawRect(
        Rect.fromLTWH(w * 0.5 - 3, y, 6, 32),
        Paint()..color = const Color(0xFFFFD54F),
      );
    }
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

  @override
  bool shouldRepaint(covariant World3DPainter oldDelegate) => true;
}
