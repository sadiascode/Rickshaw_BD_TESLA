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
    required double suspensionBounce,
    required bool hasPassenger,
    required bool isNightOrEvening,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy + suspensionBounce);
    canvas.rotate(steerVisual * 0.10);
    canvas.scale(scale);

    // Realistic soft ground shadow (stays slightly below suspension)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, 44 - suspensionBounce * 0.5),
        width: 118,
        height: 24,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.52)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Headlight beam in evening/night
    if (isNightOrEvening) {
      final beamPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            const Color(0xFFFFF59D).withValues(alpha: 0.45),
            const Color(0xFFFFF59D).withValues(alpha: 0.0),
          ],
        ).createShader(const Rect.fromLTWH(-80, -195, 160, 175));
      final beamPath = Path()
        ..moveTo(-14, -20)
        ..lineTo(-82, -195)
        ..lineTo(82, -195)
        ..lineTo(14, -20)
        ..close();
      canvas.drawPath(beamPath, beamPaint);
    }

    // Steel Rear Axle & Leaf Springs
    canvas.drawLine(
      const Offset(-46, 22),
      const Offset(46, 22),
      Paint()
        ..color = const Color(0xFF78909C)
        ..strokeWidth = 4.5,
    );
    // Chain & Pedal Crank Assembly (center-bottom)
    final pedalY = 26 + sin(wheelRotation) * 6;
    canvas.drawLine(
      const Offset(-4, 18),
      Offset(-4, pedalY),
      Paint()
        ..color = const Color(0xFFB0BEC5)
        ..strokeWidth = 3,
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(-8, pedalY), width: 10, height: 4),
      Paint()..color = const Color(0xFF212121),
    );

    // Left & Right Rear Spoked Wheels + Mudguards
    _drawWheel(canvas, const Offset(-46, 22), wheelRotation, config.wheelDesign);
    _drawWheel(canvas, const Offset(46, 22), wheelRotation, config.wheelDesign);

    // Steel Mudguards
    final mudPaint = Paint()
      ..color = config.bodyColor.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    canvas.drawArc(
      const Rect.fromLTWH(-54, -2, 16, 26),
      pi,
      pi,
      false,
      mudPaint,
    );
    canvas.drawArc(
      const Rect.fromLTWH(38, -2, 16, 26),
      pi,
      pi,
      false,
      mudPaint,
    );

    // Rickshaw Body (shaded metal/wood carriage)
    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-38, -22, 76, 46),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            config.bodyColor,
            Color.lerp(config.bodyColor, Colors.black, 0.35)!,
          ],
        ).createShader(const Rect.fromLTWH(-38, -22, 76, 46)),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = const Color(0xFFFFB800)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // Traditional Hand-Painted Rear Panel Art
    _drawRearArt(canvas, const Rect.fromLTWH(-31, -15, 62, 31), config.rearArt);

    // Rear Passenger Seat & Passenger Silhouette
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-28, -28, 56, 8),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF4E342E),
    );
    if (hasPassenger) {
      // Passenger torso & head sitting inside
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-15, -48, 30, 22),
          const Radius.circular(7),
        ),
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF1E88E5), Color(0xFF0D47A1)],
          ).createShader(const Rect.fromLTWH(-15, -48, 30, 22)),
      );
      canvas.drawCircle(
        const Offset(0, -56),
        9.5,
        Paint()..color = const Color(0xFFC68E62),
      );
      canvas.drawArc(
        const Rect.fromLTWH(-9.5, -66, 19, 12),
        pi,
        pi,
        true,
        Paint()..color = const Color(0xFF1A1A1A),
      );
    }

    // Fabric Hood with Shaded Pleats & Brass Frame
    final hoodPath = Path()
      ..moveTo(-42, -20)
      ..quadraticBezierTo(-45, -74, 0, -80)
      ..quadraticBezierTo(45, -74, 42, -20)
      ..close();
    canvas.drawPath(
      hoodPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            config.hoodColor,
            Color.lerp(config.hoodColor, Colors.black, 0.38)!,
          ],
        ).createShader(const Rect.fromLTWH(-45, -80, 90, 60)),
    );
    canvas.drawPath(
      hoodPath,
      Paint()
        ..color = const Color(0xFFFFD54F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // Hood structural ribs
    final ribPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.28)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      const Rect.fromLTWH(-36, -72, 72, 54),
      pi,
      pi,
      false,
      ribPaint,
    );
    canvas.drawArc(
      const Rect.fromLTWH(-26, -60, 52, 42),
      pi,
      pi,
      false,
      ribPaint,
    );

    // Driver (cycle rickshaw puller) leaning into turns
    canvas.save();
    canvas.translate(steerVisual * 5, 0);
    // Driver torso (lungi/shirt)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-9, -82, 18, 16),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF006A4E),
    );
    // Driver head + gamcha/cap
    canvas.drawCircle(
      const Offset(0, -89),
      7,
      Paint()..color = const Color(0xFFBC8054),
    );
    canvas.drawArc(
      const Rect.fromLTWH(-7, -96, 14, 9),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFFB71C1C),
    );
    canvas.restore();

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
        final ly = -22 - sin(t * pi) * 50;
        final c = lightColors[i % lightColors.length];
        canvas.drawCircle(
          Offset(lx, ly),
          isNightOrEvening ? 3.5 : 2.2,
          Paint()..color = c,
        );
      }
    }

    // Rear mudguard reflectors
    canvas.drawCircle(
      const Offset(-33, 15),
      3.5,
      Paint()..color = const Color(0xFFF42A41),
    );
    canvas.drawCircle(
      const Offset(33, 15),
      3.5,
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

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-24, -36, 48, 76),
        const Radius.circular(12),
      ),
      Paint()..color = Colors.black45,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-4, -44, 8, 22),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.black87,
    );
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
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-22, -10, 44, 42),
        const Radius.circular(10),
      ),
      Paint()..color = config.hoodColor,
    );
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
            : const Color(0xFFCFD8DC));

    canvas.drawOval(
      Rect.fromCenter(center: center, width: 13, height: 44),
      Paint()
        ..color = const Color(0xFF151515)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 9, height: 36),
      Paint()
        ..color = rimColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    final spokePaint = Paint()
      ..color = rimColor.withValues(alpha: 0.85)
      ..strokeWidth = 1.1;
    for (var i = 0; i < 6; i++) {
      final a = rotation + i * (pi / 6);
      final dx = cos(a) * 4;
      final dy = sin(a) * 17;
      canvas.drawLine(
        Offset(center.dx - dx, center.dy - dy),
        Offset(center.dx + dx, center.dy + dy),
        spokePaint,
      );
    }
  }

  static void _drawRearArt(Canvas canvas, Rect rect, RearArtStyle style) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(5)),
      Paint()..color = const Color(0xFF0E2319),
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
