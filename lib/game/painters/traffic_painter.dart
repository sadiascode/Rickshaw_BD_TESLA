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

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 12), width: 70, height: 14),
      Paint()..color = Colors.black.withValues(alpha: 0.35),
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
        _drawMotorcycle(canvas, v);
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
    // Tall Dhaka city bus
    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-42, -88, 84, 96),
      const Radius.circular(8),
    );
    canvas.drawRRect(rect, Paint()..color = v.primaryColor);
    // Roof stripe
    canvas.drawRect(
      const Rect.fromLTWH(-42, -88, 84, 12),
      Paint()..color = v.accentColor,
    );
    // Rear window
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-32, -68, 64, 24),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF263238),
    );
    // Taillights
    final lightColor = night ? const Color(0xFFFF1744) : const Color(0xFFD50000);
    canvas.drawCircle(const Offset(-30, -8), 5, Paint()..color = lightColor);
    canvas.drawCircle(const Offset(30, -8), 5, Paint()..color = lightColor);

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
        const Rect.fromLTWH(-26, -38, 52, 14),
        Paint()..color = Colors.white,
      );
      tp.paint(canvas, Offset(-tp.width / 2, -36));
    }
  }

  static void _drawCng(Canvas canvas, TrafficVehicle v, bool night) {
    // Iconic Green Dhaka CNG Auto-rickshaw
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-26, -46, 52, 50),
      const Radius.circular(12),
    );
    canvas.drawRRect(body, Paint()..color = v.primaryColor);
    // Yellow/cream canopy top
    final top = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-22, -52, 44, 18),
      const Radius.circular(8),
    );
    canvas.drawRRect(top, Paint()..color = v.accentColor);
    // Rear grille + meter plate
    canvas.drawRect(
      const Rect.fromLTWH(-18, -24, 36, 14),
      Paint()..color = const Color(0xFF1B1B1B),
    );
    // Taillights
    canvas.drawCircle(
      const Offset(-19, -4),
      3.5,
      Paint()..color = night ? const Color(0xFFFF1744) : Colors.red,
    );
    canvas.drawCircle(
      const Offset(19, -4),
      3.5,
      Paint()..color = night ? const Color(0xFFFF1744) : Colors.red,
    );
  }

  static void _drawCar(Canvas canvas, TrafficVehicle v, bool night) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-32, -34, 64, 38),
        const Radius.circular(8),
      ),
      Paint()..color = v.primaryColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-24, -48, 48, 20),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF263238),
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

  static void _drawMotorcycle(Canvas canvas, TrafficVehicle v) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -26, 14, 30),
        const Radius.circular(5),
      ),
      Paint()..color = v.primaryColor,
    );
    // Rider helmet
    canvas.drawCircle(
      const Offset(0, -34),
      8,
      Paint()..color = v.accentColor,
    );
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
    // Person in panjabi/kurta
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
