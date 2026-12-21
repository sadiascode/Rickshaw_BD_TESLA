import 'dart:math';
import 'package:flutter/material.dart';
import 'package:rickshaw_game/game/engine3d/camera3d.dart';
import 'package:vector_math/vector_math_64.dart' as vm;

class Mesh3D {
  static Color applyLightingAndFog({
    required Color base,
    required double shade, // 0.55..1.15 (ambient occlusion + sun)
    required double depth,
    required Color fogColor,
  }) {
    final lit = Color.fromARGB(
      (base.a * 255).round(),
      ((base.r * 255) * shade).clamp(0, 255).round(),
      ((base.g * 255) * shade).clamp(0, 255).round(),
      ((base.b * 255) * shade).clamp(0, 255).round(),
    );
    final fogFactor = ((depth - 55.0) / 115.0).clamp(0.0, 0.78);
    return Color.lerp(lit, fogColor, fogFactor)!;
  }

  static void drawQuad3D(
    Canvas canvas,
    Camera3D cam,
    Size size,
    List<vm.Vector3> corners,
    Color color,
  ) {
    final pts = <Offset>[];
    for (final c in corners) {
      final p = cam.project(c, size);
      if (p == null) return;
      pts.add(p.screen);
    }
    final path = Path()
      ..moveTo(pts[0].dx, pts[0].dy)
      ..lineTo(pts[1].dx, pts[1].dy)
      ..lineTo(pts[2].dx, pts[2].dy)
      ..lineTo(pts[3].dx, pts[3].dy)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  /// Draws a 3D box/prism centered at (cx, bottomY, cz) with (w, h, d) and directional PBR-style shading.
  static void drawBox3D(
    Canvas canvas,
    Camera3D cam,
    Size size, {
    required vm.Vector3 baseCenter,
    required double width,
    required double height,
    required double depthLen,
    required Color baseColor,
    required Color fogColor,
    double yaw = 0.0,
    bool drawShadow = false,
  }) {
    final hw = width * 0.5;
    final hd = depthLen * 0.5;
    final cy = cos(yaw);
    final sy = sin(yaw);

    vm.Vector3 localToWorld(double lx, double ly, double lz) {
      return vm.Vector3(
        baseCenter.x + lx * cy + lz * sy,
        baseCenter.y + ly,
        baseCenter.z - lx * sy + lz * cy,
      );
    }

    final centerProj = cam.project(
      vm.Vector3(baseCenter.x, baseCenter.y + height * 0.5, baseCenter.z),
      size,
    );
    if (centerProj == null) return;
    final d = centerProj.depth;

    if (drawShadow) {
      drawQuad3D(
        canvas,
        cam,
        size,
        [
          localToWorld(-hw * 1.12, 0.02, -hd * 1.12),
          localToWorld(hw * 1.12, 0.02, -hd * 1.12),
          localToWorld(hw * 1.12, 0.02, hd * 1.12),
          localToWorld(-hw * 1.12, 0.02, hd * 1.12),
        ],
        Colors.black.withValues(alpha: 0.38),
      );
    }

    // 8 vertices
    final bfl = localToWorld(-hw, 0, -hd);
    final bfr = localToWorld(hw, 0, -hd);
    final bbr = localToWorld(hw, 0, hd);
    final bbl = localToWorld(-hw, 0, hd);

    final tfl = localToWorld(-hw, height, -hd);
    final tfr = localToWorld(hw, height, -hd);
    final tbr = localToWorld(hw, height, hd);
    final tbl = localToWorld(-hw, height, hd);

    // Side faces (drawn based on camera relative X)
    if (cam.position.x < baseCenter.x) {
      drawQuad3D(
        canvas,
        cam,
        size,
        [bfl, bbl, tbl, tfl],
        applyLightingAndFog(
          base: baseColor,
          shade: 0.72,
          depth: d,
          fogColor: fogColor,
        ),
      );
    } else {
      drawQuad3D(
        canvas,
        cam,
        size,
        [bfr, bbr, tbr, tfr],
        applyLightingAndFog(
          base: baseColor,
          shade: 0.85,
          depth: d,
          fogColor: fogColor,
        ),
      );
    }

    // Top face (if camera above)
    if (cam.position.y > baseCenter.y + height) {
      drawQuad3D(
        canvas,
        cam,
        size,
        [tfl, tfr, tbr, tbl],
        applyLightingAndFog(
          base: baseColor,
          shade: 1.08,
          depth: d,
          fogColor: fogColor,
        ),
      );
    }

    // Front face (facing camera)
    drawQuad3D(
      canvas,
      cam,
      size,
      [bfl, bfr, tfr, tfl],
      applyLightingAndFog(
        base: baseColor,
        shade: 0.94,
        depth: d,
        fogColor: fogColor,
      ),
    );
  }

  /// Draws a 3D Bangladeshi Mosque with dome and twin minarets.
  static void drawMosque3D(
    Canvas canvas,
    Camera3D cam,
    Size size, {
    required vm.Vector3 baseCenter,
    required Color fogColor,
  }) {
    drawBox3D(
      canvas,
      cam,
      size,
      baseCenter: baseCenter,
      width: 6.4,
      height: 5.5,
      depthLen: 5.0,
      baseColor: const Color(0xFFECEFF1),
      fogColor: fogColor,
      drawShadow: true,
    );
    // Green & Gold Minarets
    drawBox3D(
      canvas,
      cam,
      size,
      baseCenter: vm.Vector3(baseCenter.x - 2.6, baseCenter.y + 5.5, baseCenter.z),
      width: 0.8,
      height: 3.4,
      depthLen: 0.8,
      baseColor: const Color(0xFF006A4E),
      fogColor: fogColor,
    );
    drawBox3D(
      canvas,
      cam,
      size,
      baseCenter: vm.Vector3(baseCenter.x + 2.6, baseCenter.y + 5.5, baseCenter.z),
      width: 0.8,
      height: 3.4,
      depthLen: 0.8,
      baseColor: const Color(0xFF006A4E),
      fogColor: fogColor,
    );
    // Central Dome
    final domeProj = cam.project(
      vm.Vector3(baseCenter.x, baseCenter.y + 6.4, baseCenter.z),
      size,
    );
    if (domeProj != null) {
      final r = 1.6 * domeProj.scale;
      canvas.drawCircle(
        domeProj.screen,
        r,
        Paint()
          ..color = applyLightingAndFog(
            base: const Color(0xFFFFB800),
            shade: 1.0,
            depth: domeProj.depth,
            fogColor: fogColor,
          ),
      );
    }
  }

  /// Draws a 3D tree with trunk, layered canopy, and ground shadow.
  static void drawTree3D(
    Canvas canvas,
    Camera3D cam,
    Size size, {
    required vm.Vector3 baseCenter,
    required Color fogColor,
    required bool isNight,
  }) {
    drawBox3D(
      canvas,
      cam,
      size,
      baseCenter: baseCenter,
      width: 0.45,
      height: 2.6,
      depthLen: 0.45,
      baseColor: const Color(0xFF4E342E),
      fogColor: fogColor,
      drawShadow: true,
    );
    final topProj = cam.project(
      vm.Vector3(baseCenter.x, baseCenter.y + 3.4, baseCenter.z),
      size,
    );
    if (topProj == null) return;
    final r = 1.65 * topProj.scale;
    final foliage = isNight ? const Color(0xFF143318) : const Color(0xFF2E7D32);
    canvas.drawCircle(
      topProj.screen,
      r,
      Paint()
        ..color = applyLightingAndFog(
          base: foliage,
          shade: 0.92,
          depth: topProj.depth,
          fogColor: fogColor,
        ),
    );
    canvas.drawCircle(
      Offset(topProj.screen.dx - r * 0.28, topProj.screen.dy - r * 0.25),
      r * 0.72,
      Paint()
        ..color = applyLightingAndFog(
          base: isNight ? const Color(0xFF1B4220) : const Color(0xFF388E3C),
          shade: 1.05,
          depth: topProj.depth,
          fogColor: fogColor,
        ),
    );
  }
}
