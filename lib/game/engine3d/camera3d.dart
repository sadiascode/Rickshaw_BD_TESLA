import 'dart:math';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart';

class ProjectedPoint3D {
  final Offset screen;
  final double depth;
  final double scale;
  const ProjectedPoint3D(this.screen, this.depth, this.scale);
}

class Camera3D {
  Vector3 position = Vector3(0, 3.2, -6.5);
  double yaw = 0.0; // radians
  double pitch = -0.14; // looking slightly down at the road
  double fovDeg = 62.0;

  void updateThirdPerson({
    required Vector3 targetPos,
    required double targetYaw,
    required double dt,
    required double maxHalfRoadWidth,
  }) {
    final distBack = 5.6;
    final desiredX = targetPos.x - sin(targetYaw) * distBack;
    final desiredZ = targetPos.z - cos(targetYaw) * distBack;
    final desiredY = targetPos.y + 3.1;

    // Camera collision prevention: keep camera within road/sidewalk corridor & above ground
    final clampedX = desiredX.clamp(-maxHalfRoadWidth * 1.15, maxHalfRoadWidth * 1.15);
    final clampedY = max(desiredY, targetPos.y + 1.8);

    final lerp = (dt * 8.5).clamp(0.0, 1.0);
    position.x += (clampedX - position.x) * lerp;
    position.y += (clampedY - position.y) * lerp;
    position.z += (desiredZ - position.z) * lerp;
    yaw += (targetYaw - yaw) * (dt * 7.0).clamp(0.0, 1.0);
    pitch = -0.15;
  }

  void updateFirstPerson({
    required Vector3 targetPos,
    required double targetYaw,
  }) {
    position.setValues(
      targetPos.x + sin(targetYaw) * 0.45,
      targetPos.y + 1.55,
      targetPos.z + cos(targetYaw) * 0.45,
    );
    yaw = targetYaw;
    pitch = -0.06;
  }

  ProjectedPoint3D? project(Vector3 world, Size size) {
    final dx = world.x - position.x;
    final dy = world.y - position.y;
    final dz = world.z - position.z;

    // Rotate by -yaw around Y
    final cy = cos(-yaw);
    final sy = sin(-yaw);
    final rx = dx * cy - dz * sy;
    final rz = dx * sy + dz * cy;

    // Rotate by -pitch around X
    final cp = cos(-pitch);
    final sp = sin(-pitch);
    final ry = dy * cp - rz * sp;
    final depth = dy * sp + rz * cp;

    // Near-plane culling
    if (depth < 0.35 || depth > 175.0) return null;

    final focal = (size.height * 0.5) / tan((fovDeg * pi / 180.0) * 0.5);
    final scale = focal / depth;
    final sx = size.width * 0.5 + rx * scale;
    final syScreen = size.height * 0.52 - ry * scale;

    return ProjectedPoint3D(Offset(sx, syScreen), depth, scale);
  }
}
