import 'dart:math';
import 'package:flutter/material.dart';
import 'package:rickshaw_game/models/rickshaw_config.dart';

class RickshawRenderer {
  static void drawBehindView(
    Canvas canvas,
    Offset center,
    double scale,
    RickshawConfig config, {
    required double wheelRotation,
    required double steerVisual,
    required bool hasPassenger,
    required bool isNightOrEvening,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(steerVisual * 0.09);
    canvas.scale(scale);

    // Shadow on asphalt
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 44), width: 112, height: 22),
      Paint()..color = Colors.black.withValues(alpha: 0.45),
    );

    // Headlight beam in evening/night
    if (isNightOrEvening) {
      final beamPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            const Color(0xFFFFF59D).withValues(alpha: 0.42),
            const Color(0xFFFFF59D).withValues(alpha: 0.0),
          ],
        ).createShader(const Rect.fromLTWH(-70, -180, 140, 160));
      final beamPath = Path()
        ..moveTo(-14, -20)
        ..lineTo(-75, -180)
        ..lineTo(75, -180)
        ..lineTo(14, -20)
        ..close();
      canvas.drawPath(beamPath, beamPaint);
    }

    // Left & Right Rear Wheels with spinning spokes
    _drawWheel(canvas, const Offset(-44, 22), wheelRotation, config.wheelDesign);
    _drawWheel(canvas, const Offset(44, 22), wheelRotation, config.wheelDesign);

    // Axle
    canvas.drawLine(
      const Offset(-44, 22),
      const Offset(44, 22),
      Paint()
        ..color = Colors.grey.shade400
        ..strokeWidth = 4,
    );

    // Rickshaw Body (lower carriage)
    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-38, -22, 76, 46),
      const Radius.circular(10),
    );
    canvas.drawRRect(bodyRect, Paint()..color = config.bodyColor);
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = const Color(0xFFFFB800)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Traditional Rear-Panel Artwork
    _drawRearArt(canvas, const Rect.fromLTWH(-30, -14, 60, 30), config.rearArt);

    // Seat & Passenger silhouette (visible above rear panel)
    if (hasPassenger) {
      // Passenger torso & head sitting inside
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-14, -46, 28, 24),
          const Radius.circular(8),
        ),
        Paint()..color = const Color(0xFF1565C0),
      );
      canvas.drawCircle(
        const Offset(0, -54),
        10,
        Paint()..color = const Color(0xFFD7A87E),
      );
    }

    // Colorful Folded/Raised Hood
    final hoodPath = Path()
      ..moveTo(-42, -20)
      ..quadraticBezierTo(-46, -72, 0, -78)
      ..quadraticBezierTo(46, -72, 42, -20)
      ..close();
    canvas.drawPath(hoodPath, Paint()..color = config.hoodColor);
    canvas.drawPath(
      hoodPath,
      Paint()
        ..color = const Color(0xFFFFD54F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Hood ribs
    final ribPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.22)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      const Rect.fromLTWH(-34, -70, 68, 52),
      pi,
      pi,
      false,
      ribPaint,
    );

    // Driver head & shoulders peeking above center
    canvas.drawCircle(
      Offset(steerVisual * 4, -84),
      7.5,
      Paint()..color = const Color(0xFF263238),
    );

    // Decorative Fairy Lights
    if (config.decorativeLights) {
      final lightColors = [
        const Color(0xFFFFEB3B),
        const Color(0xFFF42A41),
        const Color(0xFF00E676),
        const Color(0xFF40C4FF),
      ];
      for (var i = 0; i < 7; i++) {
        final t = i / 6.0;
        final lx = -34 + t * 68;
        final ly = -22 - sin(t * pi) * 48;
        final c = lightColors[i % lightColors.length];
        canvas.drawCircle(
          Offset(lx, ly),
          isNightOrEvening ? 3.5 : 2.3,
          Paint()..color = c,
        );
      }
    }

    // Rear mudguard reflectors
    canvas.drawCircle(
      const Offset(-32, 16),
      4,
      Paint()..color = const Color(0xFFF42A41),
    );
    canvas.drawCircle(
      const Offset(32, 16),
      4,
      Paint()..color = const Color(0xFFF42A41),
    );

    canvas.restore();
  }

  static void drawTopDown(
    Canvas canvas,
    Offset center,
    double scale,
    RickshawConfig config, {
    required double steerVisual,
    required bool hasPassenger,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(steerVisual * 0.18);
    canvas.scale(scale);

    // Shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-24, -36, 48, 76),
        const Radius.circular(12),
      ),
      Paint()..color = Colors.black45,
    );

    // Front wheel
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-4, -44, 8, 22),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.black87,
    );

    // Rear wheels
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-28, 6, 8, 26),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.black87,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(20, 6, 8, 26),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.black87,
    );

    // Hood / Canopy
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-22, -10, 44, 42),
        const Radius.circular(10),
      ),
      Paint()..color = config.hoodColor,
    );

    // Body trim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-18, -6, 36, 34),
        const Radius.circular(8),
      ),
      Paint()
        ..color = config.bodyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Driver
    canvas.drawCircle(
      const Offset(0, -20),
      8,
      Paint()..color = const Color(0xFF006A4E),
    );
    if (hasPassenger) {
      canvas.drawCircle(
        const Offset(0, 8),
        7,
        Paint()..color = const Color(0xFFFFB800),
      );
    }

    canvas.restore();
  }

  static void _drawWheel(
    Canvas canvas,
    Offset center,
    double rotation,
    WheelDesign design,
  ) {
    final rimColor = design == WheelDesign.brassRim
        ? const Color(0xFFFFB800)
        : (design == WheelDesign.neonAlloy
            ? const Color(0xFF00E5FF)
            : Colors.grey.shade300);

    canvas.drawOval(
      Rect.fromCenter(center: center, width: 14, height: 42),
      Paint()
        ..color = const Color(0xFF1A1A1A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 10, height: 34),
      Paint()
        ..color = rimColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Rotating spokes
    final spokePaint = Paint()
      ..color = rimColor.withValues(alpha: 0.85)
      ..strokeWidth = 1.2;
    for (var i = 0; i < 4; i++) {
      final a = rotation + i * (pi / 4);
      final dx = cos(a) * 4;
      final dy = sin(a) * 16;
      canvas.drawLine(
        Offset(center.dx - dx, center.dy - dy),
        Offset(center.dx + dx, center.dy + dy),
        spokePaint,
      );
    }
  }

  static void _drawRearArt(Canvas canvas, Rect rect, RearArtStyle style) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      Paint()..color = const Color(0xFF10281E),
    );
    final c = rect.center;
    switch (style) {
      case RearArtStyle.shaplaFlower:
        canvas.drawCircle(c, 8, Paint()..color = const Color(0xFFF48FB1));
        canvas.drawCircle(
          Offset(c.dx - 7, c.dy + 2),
          5,
          Paint()..color = const Color(0xFFEC407A),
        );
        canvas.drawCircle(
          Offset(c.dx + 7, c.dy + 2),
          5,
          Paint()..color = const Color(0xFFEC407A),
        );
        break;
      case RearArtStyle.tigerBengal:
        canvas.drawCircle(c, 9, Paint()..color = const Color(0xFFFF9800));
        canvas.drawLine(
          Offset(c.dx - 5, c.dy - 4),
          Offset(c.dx + 5, c.dy - 4),
          Paint()
            ..color = Colors.black
            ..strokeWidth = 2,
        );
        break;
      case RearArtStyle.tajMahal:
        canvas.drawRect(
          Rect.fromCenter(center: Offset(c.dx, c.dy + 4), width: 22, height: 10),
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          Offset(c.dx, c.dy - 3),
          7,
          Paint()..color = Colors.white,
        );
        break;
      case RearArtStyle.villageBoat:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(c.dx, c.dy + 2), width: 28, height: 14),
          0,
          pi,
          true,
          Paint()..color = const Color(0xFF8D6E63),
        );
        canvas.drawRect(
          Rect.fromCenter(center: Offset(c.dx, c.dy - 4), width: 10, height: 7),
          Paint()..color = const Color(0xFFFFB800),
        );
        break;
      case RearArtStyle.cinemaPoster:
        canvas.drawCircle(
          Offset(c.dx - 6, c.dy),
          7,
          Paint()..color = const Color(0xFFFFEB3B),
        );
        canvas.drawCircle(
          Offset(c.dx + 6, c.dy),
          7,
          Paint()..color = const Color(0xFFF42A41),
        );
        break;
    }
  }
}
