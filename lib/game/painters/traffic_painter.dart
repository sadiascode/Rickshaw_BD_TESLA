import 'package:flutter/material.dart';
import 'package:rickshaw_game/models/traffic_vehicle.dart';

class TrafficRenderer {
  static void drawVehicle(
    Canvas canvas,
    Offset pos,
    double scale,
    TrafficVehicle v, {
    required bool isNightOrEvening,
  }) {
    if (scale <= 0.04) return;
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(scale);

    // Soft ground shadow
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 10), width: 76, height: 16),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    switch (v.type) {
      case TrafficType.localBus:
        _drawBus(canvas, v, isNightOrEvening);
        break;
      case TrafficType.cngAuto:
        _drawCng(canvas, v, isNightOrEvening);
        break;
      case TrafficType.car:
        _drawCar(canvas, v, isNightOrEvening);
        break;
      case TrafficType.motorcycle:
        _drawMotorcycle(canvas, v, isNightOrEvening);
        break;
      case TrafficType.truck:
        _drawTruck(canvas, v, isNightOrEvening);
        break;
      case TrafficType.van:
        _drawVan(canvas, v, isNightOrEvening);
        break;
      case TrafficType.otherRickshaw:
        _drawRivalRickshaw(canvas, v);
        break;
      case TrafficType.pedestrian:
        _drawPedestrian(canvas, v);
        break;
    }

    canvas.restore();
  }

  static void _drawBus(Canvas canvas, TrafficVehicle v, bool night) {
    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-44, -92, 88, 98),
      const Radius.circular(7),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            v.primaryColor,
            Color.lerp(v.primaryColor, Colors.black, 0.35)!,
          ],
        ).createShader(const Rect.fromLTWH(-44, -92, 88, 98)),
    );
    // Roof rack & accent stripe
    canvas.drawRect(
      const Rect.fromLTWH(-40, -96, 80, 5),
      Paint()..color = const Color(0xFF455A64),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-44, -84, 88, 10),
      Paint()..color = v.accentColor,
    );
    // Rear window with subtle reflection
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-33, -68, 66, 24),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF1C262B),
    );
    // Bumper & tires
    canvas.drawRect(
      const Rect.fromLTWH(-42, 0, 14, 10),
      Paint()..color = const Color(0xFF151515),
    );
    canvas.drawRect(
      const Rect.fromLTWH(28, 0, 14, 10),
      Paint()..color = const Color(0xFF151515),
    );
    // Taillights
    final lightColor = night ? const Color(0xFFFF1744) : const Color(0xFFD50000);
    canvas.drawCircle(const Offset(-32, -8), 5, Paint()..color = lightColor);
    canvas.drawCircle(const Offset(32, -8), 5, Paint()..color = lightColor);

    if (v.labelBn != null) {
      final tp = TextPainter(
        text: TextSpan(
          text: v.labelBn,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.drawRect(
        const Rect.fromLTWH(-28, -38, 56, 15),
        Paint()..color = Colors.white,
      );
      tp.paint(canvas, Offset(-tp.width / 2, -35));
    }
  }

  static void _drawCng(Canvas canvas, TrafficVehicle v, bool night) {
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-27, -46, 54, 48),
      const Radius.circular(11),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            v.primaryColor,
            Color.lerp(v.primaryColor, Colors.black, 0.35)!,
          ],
        ).createShader(const Rect.fromLTWH(-27, -46, 54, 48)),
    );
    final top = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-23, -53, 46, 18),
      const Radius.circular(8),
    );
    canvas.drawRRect(top, Paint()..color = v.accentColor);
    // Rear engine grille & protective cage bars
    canvas.drawRect(
      const Rect.fromLTWH(-18, -24, 36, 14),
      Paint()..color = const Color(0xFF1A1A1A),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-24, -4, 10, 8),
      Paint()..color = const Color(0xFF151515),
    );
    canvas.drawRect(
      const Rect.fromLTWH(14, -4, 10, 8),
      Paint()..color = const Color(0xFF151515),
    );
    canvas.drawCircle(
      const Offset(-19, -5),
      3.5,
      Paint()..color = night ? const Color(0xFFFF1744) : Colors.red,
    );
    canvas.drawCircle(
      const Offset(19, -5),
      3.5,
      Paint()..color = night ? const Color(0xFFFF1744) : Colors.red,
    );
  }

  static void _drawCar(Canvas canvas, TrafficVehicle v, bool night) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-33, -34, 66, 36),
        const Radius.circular(7),
      ),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            v.primaryColor,
            Color.lerp(v.primaryColor, Colors.black, 0.32)!,
          ],
        ).createShader(const Rect.fromLTWH(-33, -34, 66, 36)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-24, -48, 48, 20),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF1F2A30),
    );
    canvas.drawCircle(
      const Offset(-23, -8),
      4,
      Paint()..color = night ? const Color(0xFFFF1744) : Colors.redAccent,
    );
    canvas.drawCircle(
      const Offset(23, -8),
      4,
      Paint()..color = night ? const Color(0xFFFF1744) : Colors.redAccent,
    );
  }

  static void _drawTruck(Canvas canvas, TrafficVehicle v, bool night) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-40, -56, 80, 58),
        const Radius.circular(6),
      ),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            v.primaryColor,
            Color.lerp(v.primaryColor, Colors.black, 0.35)!,
          ],
        ).createShader(const Rect.fromLTWH(-40, -56, 80, 58)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-30, -78, 60, 26),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF1F2A30),
    );
    canvas.drawCircle(
      const Offset(-30, -8),
      5,
      Paint()..color = night ? const Color(0xFFFF1744) : Colors.redAccent,
    );
    canvas.drawCircle(
      const Offset(30, -8),
      5,
      Paint()..color = night ? const Color(0xFFFF1744) : Colors.redAccent,
    );
  }

  static void _drawVan(Canvas canvas, TrafficVehicle v, bool night) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-30, -42, 60, 44),
        const Radius.circular(6),
      ),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            v.primaryColor,
            Color.lerp(v.primaryColor, Colors.black, 0.32)!,
          ],
        ).createShader(const Rect.fromLTWH(-30, -42, 60, 44)),
    );
    canvas.drawCircle(
      const Offset(-22, -8),
      4,
      Paint()..color = night ? const Color(0xFFFF1744) : Colors.redAccent,
    );
    canvas.drawCircle(
      const Offset(22, -8),
      4,
      Paint()..color = night ? const Color(0xFFFF1744) : Colors.redAccent,
    );
  }

  static void _drawMotorcycle(Canvas canvas, TrafficVehicle v, bool night) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -26, 14, 30),
        const Radius.circular(5),
      ),
      Paint()..color = v.primaryColor,
    );
    canvas.drawCircle(
      const Offset(0, -34),
      8,
      Paint()..color = v.accentColor,
    );
    if (night) {
      canvas.drawCircle(
        const Offset(0, -6),
        3,
        Paint()..color = const Color(0xFFFF1744),
      );
    }
  }

  static void _drawRivalRickshaw(Canvas canvas, TrafficVehicle v) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-22, -20, 44, 28),
        const Radius.circular(6),
      ),
      Paint()..color = v.primaryColor,
    );
    final hood = Path()
      ..moveTo(-24, -18)
      ..quadraticBezierTo(-24, -50, 0, -54)
      ..quadraticBezierTo(24, -50, 24, -18)
      ..close();
    canvas.drawPath(hood, Paint()..color = v.accentColor);
  }

  static void _drawPedestrian(Canvas canvas, TrafficVehicle v) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -26, 14, 24),
        const Radius.circular(5),
      ),
      Paint()..color = v.primaryColor,
    );
    canvas.drawCircle(
      const Offset(0, -33),
      6,
      Paint()..color = v.accentColor,
    );
  }
}
