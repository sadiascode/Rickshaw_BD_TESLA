import 'dart:math';
import 'package:flutter/material.dart';
import 'package:rickshaw_game/game/painters/rickshaw_painter.dart';
import 'package:rickshaw_game/game/painters/traffic_painter.dart';
import 'package:rickshaw_game/game/rickshaw_engine.dart';
import 'package:rickshaw_game/game/road/road_segment.dart';
import 'package:rickshaw_game/models/game_mode.dart';
import 'package:rickshaw_game/models/game_settings.dart';
import 'package:rickshaw_game/models/passenger_mission.dart';
import 'package:rickshaw_game/models/weather_time.dart';

class _ProjectedSlice {
  final double z;
  final double y;
  final double cx;
  final double halfWidth;
  final double scale;
  final RoadSegment seg;

  const _ProjectedSlice({
    required this.z,
    required this.y,
    required this.cx,
    required this.halfWidth,
    required this.scale,
    required this.seg,
  });
}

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

    _paint25DCurvedWorld(canvas, size);
  }

  void _paint25DCurvedWorld(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final horizonY = h * 0.33;

    // 1. Atmospheric Sky
    final skyColors = switch (timeOfDay) {
      TimeOfDayMode.morning => const [Color(0xFF42A5F5), Color(0xFF90CAF9), Color(0xFFE1F5FE)],
      TimeOfDayMode.day => const [Color(0xFF1976D2), Color(0xFF90CAF9), Color(0xFFE1F5FE)],
      TimeOfDayMode.evening => const [Color(0xFF311B92), Color(0xFFD84315), Color(0xFFFFAB91)],
      TimeOfDayMode.night => const [Color(0xFF040812), Color(0xFF0D1B2A), Color(0xFF1B263B)],
    };
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, horizonY + 12),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: skyColors,
        ).createShader(Rect.fromLTWH(0, 0, w, horizonY + 12)),
    );

    // Sun / Moon
    if (timeOfDay == TimeOfDayMode.day) {
      canvas.drawCircle(
        Offset(w * 0.82, h * 0.11),
        22,
        Paint()..color = const Color(0xFFFFF59D).withValues(alpha: 0.9),
      );
    } else if (timeOfDay == TimeOfDayMode.evening) {
      canvas.drawCircle(
        Offset(w * 0.5, horizonY - 10),
        28,
        Paint()..color = const Color(0xFFFF7043).withValues(alpha: 0.85),
      );
    } else {
      canvas.drawCircle(
        Offset(w * 0.82, h * 0.10),
        17,
        Paint()..color = const Color(0xFFFFF9C4),
      );
    }

    // Distant Dhaka Skyline / Village Foliage
    _drawHorizonSilhouette(canvas, w, horizonY);

    // 2. Build Curved Perspective Slices (near to far, then draw far to near)
    const sliceCount = 26;
    const maxDrawDist = 156.0;
    final slices = <_ProjectedSlice>[];

    double curveDx = 0.0;
    double curveX = 0.0;
    final baseCenterX = w * 0.5 - engine.playerHeadingOffset * w * 0.08;

    for (var i = 0; i <= sliceCount; i++) {
      final t = i / sliceCount; // 0 = near (bottom), 1 = far (horizon)
      final p = pow(t, 1.85).toDouble();
      final dz = p * maxDrawDist;
      final z = engine.roadZ + dz;
      final seg = engine.roadNetwork.segmentAt(z);

      // Accumulate road curvature into the horizon
      curveDx += seg.curvature * 2.1;
      curveX += curveDx * (w * 0.0026);

      final y = h - (h - horizonY) * (1.0 - pow(1.0 - t, 1.55)) - seg.elevation * (1.0 - t) * 14;
      final scale = (1.0 - t * 0.88).clamp(0.10, 1.0);
      final halfWidth = (w * 0.47) * scale * seg.widthFactor;

      slices.add(
        _ProjectedSlice(
          z: z,
          y: y,
          cx: baseCenterX + curveX,
          halfWidth: halfWidth,
          scale: scale,
          seg: seg,
        ),
      );
    }

    // Helper to project any world (z, laneX) onto the curved road spline
    ({Offset pos, double scale})? project(double targetZ, double laneX) {
      final dz = targetZ - engine.roadZ;
      if (dz < -2.0 || dz > maxDrawDist) return null;
      // Find bracketing slices
      for (var i = 0; i < slices.length - 1; i++) {
        final sNear = slices[i];
        final sFar = slices[i + 1];
        if (targetZ >= sNear.z && targetZ <= sFar.z) {
          final frac = ((targetZ - sNear.z) / (sFar.z - sNear.z)).clamp(0.0, 1.0);
          final y = sNear.y + (sFar.y - sNear.y) * frac;
          final cx = sNear.cx + (sFar.cx - sNear.cx) * frac;
          final hw = sNear.halfWidth + (sFar.halfWidth - sNear.halfWidth) * frac;
          final sc = sNear.scale + (sFar.scale - sNear.scale) * frac;
          return (pos: Offset(cx + laneX * hw, y), scale: sc);
        }
      }
      return null;
    }

    // 3. Draw Ground & Curved Road Strips (far to near)
    final locId = engine.currentLocation.id;
    final groundColor = timeOfDay == TimeOfDayMode.night
        ? const Color(0xFF141619)
        : switch (locId) {
            'village' => const Color(0xFF3A5F24),
            'dhanmondi' => const Color(0xFF2D4C2B),
            'old_dhaka' => const Color(0xFF543C32),
            'new_market' => const Color(0xFF4A443D),
            _ => const Color(0xFF423F3B),
          };

    final asphaltBase = _isRainy
        ? const Color(0xFF1E262B)
        : (timeOfDay == TimeOfDayMode.night
            ? const Color(0xFF1C1F24)
            : const Color(0xFF32363C));

    for (var i = slices.length - 2; i >= 0; i--) {
      final near = slices[i];
      final far = slices[i + 1];

      // Shoulder / Ground strip
      canvas.drawRect(
        Rect.fromLTRB(0, far.y - 1, w, near.y + 1),
        Paint()..color = groundColor,
      );

      // Concrete Footpath & Roadside Drain
      final footExtra = near.halfWidth * 0.24;
      final farFootExtra = far.halfWidth * 0.24;
      final footpathPath = Path()
        ..moveTo(far.cx - far.halfWidth - farFootExtra, far.y)
        ..lineTo(far.cx + far.halfWidth + farFootExtra, far.y)
        ..lineTo(near.cx + near.halfWidth + footExtra, near.y)
        ..lineTo(near.cx - near.halfWidth - footExtra, near.y)
        ..close();
      canvas.drawPath(
        footpathPath,
        Paint()
          ..color = timeOfDay == TimeOfDayMode.night
              ? const Color(0xFF26292E)
              : const Color(0xFF6D6A64),
      );

      // Branching Side Roads at Intersections
      if (near.seg.intersection != IntersectionType.none) {
        final branchColor = asphaltBase;
        if (near.seg.intersection == IntersectionType.leftBranch ||
            near.seg.intersection == IntersectionType.fourWay ||
            near.seg.intersection == IntersectionType.roundabout) {
          canvas.drawRect(
            Rect.fromLTRB(0, far.y, near.cx, near.y),
            Paint()..color = branchColor,
          );
        }
        if (near.seg.intersection == IntersectionType.rightBranch ||
            near.seg.intersection == IntersectionType.fourWay ||
            near.seg.intersection == IntersectionType.roundabout) {
          canvas.drawRect(
            Rect.fromLTRB(near.cx, far.y, w, near.y),
            Paint()..color = branchColor,
          );
        }
      }

      // Main Curved Asphalt Road
      final roadPoly = Path()
        ..moveTo(far.cx - far.halfWidth, far.y)
        ..lineTo(far.cx + far.halfWidth, far.y)
        ..lineTo(near.cx + near.halfWidth, near.y)
        ..lineTo(near.cx - near.halfWidth, near.y)
        ..close();
      final bandEven = (near.seg.index % 2) == 0;
      canvas.drawPath(
        roadPoly,
        Paint()
          ..color = bandEven
              ? asphaltBase
              : Color.lerp(asphaltBase, Colors.black, 0.08)!,
      );

      // Roundabout Island
      if (near.seg.intersection == IntersectionType.roundabout) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset((near.cx + far.cx) / 2, (near.y + far.y) / 2),
            width: near.halfWidth * 0.55,
            height: (near.y - far.y) * 0.75,
          ),
          Paint()..color = const Color(0xFF2E7D32),
        );
      }

      // Red & White Dhaka Curbs
      final curbColor = bandEven ? const Color(0xFFC62828) : const Color(0xFFE0E0E0);
      final curbW = (2.5 + near.scale * 4.5);
      canvas.drawLine(
        Offset(far.cx - far.halfWidth, far.y),
        Offset(near.cx - near.halfWidth, near.y),
        Paint()
          ..color = curbColor
          ..strokeWidth = curbW,
      );
      canvas.drawLine(
        Offset(far.cx + far.halfWidth, far.y),
        Offset(near.cx + near.halfWidth, near.y),
        Paint()
          ..color = curbColor
          ..strokeWidth = curbW,
      );

      // Center Dashed Divider
      if (bandEven) {
        canvas.drawLine(
          Offset(far.cx, far.y),
          Offset(near.cx, near.y),
          Paint()
            ..color = const Color(0xFFFFD54F).withValues(alpha: 0.78)
            ..strokeWidth = 1.4 + near.scale * 3.0,
        );
      }

      // Zebra Crosswalk
      if (near.seg.hasCrosswalk) {
        for (var s = -3; s <= 3; s++) {
          final sx = near.cx + s * (near.halfWidth * 0.24);
          canvas.drawLine(
            Offset(sx, near.y),
            Offset(far.cx + s * (far.halfWidth * 0.24), far.y),
            Paint()
              ..color = Colors.white.withValues(alpha: 0.65)
              ..strokeWidth = 2.0 + near.scale * 4.5,
          );
        }
      }

      // Realistic Dhaka Pothole / Asphalt Patch
      if (near.seg.potholeLaneX != null &&
          graphicsQuality != GraphicsQuality.low) {
        final px = near.cx + near.seg.potholeLaneX! * near.halfWidth * 0.7;
        final py = (near.y + far.y) * 0.5;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(px, py),
            width: 18 * near.scale,
            height: 7 * near.scale,
          ),
          Paint()..color = const Color(0xFF1A1C1E),
        );
      }

      // Waterlogged puddles in Rain
      if (_isRainy &&
          near.seg.index % 4 == 0 &&
          graphicsQuality != GraphicsQuality.low) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(
              near.cx + near.halfWidth * (near.seg.index.isEven ? 0.35 : -0.35),
              (near.y + far.y) * 0.5,
            ),
            width: near.halfWidth * 0.42,
            height: (near.y - far.y) * 0.6,
          ),
          Paint()..color = const Color(0xFF81D4FA).withValues(alpha: 0.20),
        );
      }

      // Overhead Electric Poles & Tangled Dhaka Wires every 5 segments
      if (near.seg.index % 5 == 0 && graphicsQuality != GraphicsQuality.low) {
        final poleX = near.cx - near.halfWidth * 1.12;
        final poleTopY = near.y - 95 * near.scale;
        canvas.drawLine(
          Offset(poleX, near.y),
          Offset(poleX, poleTopY),
          Paint()
            ..color = const Color(0xFF263238)
            ..strokeWidth = 2.0 + near.scale * 3.0,
        );
        // Sagging overhead wires across the street
        final rightPoleX = near.cx + near.halfWidth * 1.12;
        final wirePaint = Paint()
          ..color = Colors.black.withValues(alpha: 0.55)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;
        for (var wIdx = 0; wIdx < 2; wIdx++) {
          final wy = poleTopY + wIdx * 7 * near.scale;
          final wirePath = Path()
            ..moveTo(poleX, wy)
            ..quadraticBezierTo(
              near.cx,
              wy + 16 * near.scale,
              rightPoleX,
              wy,
            );
          canvas.drawPath(wirePath, wirePaint);
        }
        // Streetlamp glow at night
        if (_isNightOrEvening) {
          canvas.drawCircle(
            Offset(poleX + 8 * near.scale, poleTopY + 4 * near.scale),
            5 * near.scale,
            Paint()..color = const Color(0xFFFFD54F),
          );
        }
      }
    }

    // 4. Roadside Buildings, Tea Stalls, Trees (far to near)
    final visibleProps = engine.props
        .where((pr) => pr.roadZ > engine.roadZ && pr.roadZ < engine.roadZ + 152)
        .toList()
      ..sort((a, b) => b.roadZ.compareTo(a.roadZ));

    for (final pr in visibleProps) {
      final proj = project(pr.roadZ, pr.isLeft ? -1.36 : 1.36);
      if (proj == null) continue;
      _drawRealisticRoadsideProp(canvas, proj.pos, proj.scale, pr);
    }

    // Traffic Light
    final lightProj = project(engine.nextLightZ, 1.08);
    if (lightProj != null) {
      _drawTrafficLight(
        canvas,
        lightProj.pos,
        lightProj.scale,
        engine.lightState,
      );
    }

    // Passenger Pickup / Destination Marker
    final mission = engine.activeMission;
    if (mission != null) {
      if (mission.status == MissionStatus.waitingAtRoadside) {
        final pProj = project(mission.spawnRoadZ, mission.spawnLaneX);
        if (pProj != null) {
          _drawPickupBeacon(canvas, pProj.pos, pProj.scale);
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

    // 5. Traffic Vehicles (far to near)
    final visibleTraffic = engine.traffic
        .where((v) => v.roadZ > engine.roadZ - 1 && v.roadZ < engine.roadZ + 152)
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

    // 6. Player Rickshaw (anchored on near slice)
    final nearSlice = slices.first;
    final playerX =
        nearSlice.cx + engine.playerLaneX * (nearSlice.halfWidth * 0.85);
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
      suspensionBounce: engine.suspensionBounce,
      hasPassenger: hasPassenger,
      isNightOrEvening: _isNightOrEvening,
    );

    // 7. Rain Overlay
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

  void _drawHorizonSilhouette(Canvas canvas, double w, double horizonY) {
    final color = timeOfDay == TimeOfDayMode.night
        ? const Color(0xFF0A141E)
        : const Color(0xFF28353B);
    final paint = Paint()..color = color;
    for (var i = 0; i < 14; i++) {
      final bx = i * (w / 13);
      final bh = engine.currentLocation.isVillage
          ? 14.0 + (i % 3) * 8.0
          : 26.0 + (i % 4) * 16.0;
      canvas.drawRect(
        Rect.fromLTWH(bx, horizonY - bh, w / 13 + 2, bh),
        paint,
      );
    }
  }

  void _drawRealisticRoadsideProp(
    Canvas canvas,
    Offset pos,
    double scale,
    RoadsideProp prop,
  ) {
    if (scale < 0.14) return;
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(scale);

    if (prop.kind == 4) {
      // Natural shaded banyan/rain tree
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 4), width: 48, height: 12),
        Paint()..color = Colors.black.withValues(alpha: 0.35),
      );
      canvas.drawRect(
        const Rect.fromLTWH(-6, -42, 12, 42),
        Paint()..color = const Color(0xFF4E342E),
      );
      canvas.drawCircle(
        const Offset(-10, -50),
        20,
        Paint()..color = const Color(0xFF1B5E20),
      );
      canvas.drawCircle(
        const Offset(10, -52),
        19,
        Paint()..color = const Color(0xFF2E7D32),
      );
      canvas.drawCircle(
        const Offset(0, -64),
        21,
        Paint()..color = const Color(0xFF388E3C),
      );
    } else {
      // Multi-story Dhaka concrete/brick building + location-specific facade
      final locId = engine.currentLocation.id;
      final isOldDhaka = locId == 'old_dhaka';
      final isNewMarket = locId == 'new_market';
      final isDhanmondi = locId == 'dhanmondi';

      final facadeColor = isOldDhaka
          ? const Color(0xFF7B3F2E) // Historic Old Dhaka brick-red
          : (isDhanmondi
              ? const Color(0xFF607D8B) // Modern Dhanmondi concrete
              : (isNewMarket ? const Color(0xFF6D4C41) : prop.color));

      final buildingH = (isOldDhaka ? 68.0 : 58.0) + prop.stories * 22.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-40, -buildingH, 80, buildingH),
          const Radius.circular(3),
        ),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              facadeColor,
              Color.lerp(facadeColor, Colors.black, 0.35)!,
            ],
          ).createShader(Rect.fromLTWH(-40, -buildingH, 80, buildingH)),
      );

      // Upper floor grilled windows / balconies
      for (var floor = 1; floor <= prop.stories; floor++) {
        final wy = -52.0 - floor * 20.0;
        if (wy < -buildingH + 6) continue;
        final winColor = _isNightOrEvening
            ? const Color(0xFFFFE082).withValues(alpha: 0.75)
            : const Color(0xFF263238);
        if (isOldDhaka) {
          // Arched Mughal-style Old Dhaka windows
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              Rect.fromLTWH(-28, wy, 18, 13),
              topLeft: const Radius.circular(9),
              topRight: const Radius.circular(9),
            ),
            Paint()..color = winColor,
          );
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              Rect.fromLTWH(10, wy, 18, 13),
              topLeft: const Radius.circular(9),
              topRight: const Radius.circular(9),
            ),
            Paint()..color = winColor,
          );
        } else {
          canvas.drawRect(Rect.fromLTWH(-28, wy, 18, 12), Paint()..color = winColor);
          canvas.drawRect(Rect.fromLTWH(10, wy, 18, 12), Paint()..color = winColor);
        }
      }

      // Ground-floor awning (colorful market awning in New Market, tin in others)
      canvas.drawRect(
        const Rect.fromLTWH(-44, -44, 88, 7),
        Paint()
          ..color = isNewMarket
              ? const Color(0xFFD84315)
              : const Color(0xFF37474F),
      );

      // Dhanmondi roadside green tree next to residential block
      if (isDhanmondi) {
        canvas.drawCircle(
          const Offset(34, -26),
          14,
          Paint()..color = const Color(0xFF2E7D32),
        );
      }

      // Bangla Shop Signboard
      if (graphicsQuality != GraphicsQuality.low) {
        canvas.drawRect(
          const Rect.fromLTWH(-36, -36, 72, 17),
          Paint()
            ..color = _isNightOrEvening
                ? const Color(0xFFFFF59D)
                : const Color(0xFFFAFAFA),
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
        )..layout(maxWidth: 66);
        tp.paint(canvas, Offset(-tp.width / 2, -33));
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
      const Rect.fromLTWH(-3, -78, 6, 78),
      Paint()..color = Colors.grey.shade700,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-12, -90, 24, 44),
        const Radius.circular(5),
      ),
      Paint()..color = Colors.black,
    );
    canvas.drawCircle(
      const Offset(0, -80),
      5,
      Paint()
        ..color = state == TrafficLightState.red
            ? Colors.redAccent
            : Colors.red.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      const Offset(0, -68),
      5,
      Paint()
        ..color = state == TrafficLightState.yellow
            ? Colors.amber
            : Colors.amber.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      const Offset(0, -56),
      5,
      Paint()
        ..color = state == TrafficLightState.green
            ? Colors.greenAccent
            : Colors.green.withValues(alpha: 0.25),
    );
    canvas.restore();
  }

  void _drawPickupBeacon(Canvas canvas, Offset pos, double scale) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(scale);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 54, height: 18),
      Paint()
        ..color = const Color(0xFF00E676).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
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
        ..color = const Color(0xFFF42A41).withValues(alpha: 0.78)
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
