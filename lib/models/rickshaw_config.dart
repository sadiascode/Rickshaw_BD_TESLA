import 'package:flutter/material.dart';

enum RearArtStyle {
  tajMahal,
  tigerBengal,
  shaplaFlower,
  villageBoat,
  cinemaPoster,
}

enum WheelDesign {
  classicSpoke,
  brassRim,
  neonAlloy,
}

enum SeatDesign {
  redRexine,
  emeraldVelvet,
  royalPattern,
}

enum BellType {
  classicTring,
  brassDouble,
  melodyBell,
}

class RickshawPreset {
  final String id;
  final String nameEn;
  final String nameBn;
  final int price;
  final double maxSpeedKmh;
  final double accelerationFactor;
  final double handlingFactor;
  final Color bodyColor;
  final Color hoodColor;
  final RearArtStyle rearArt;

  const RickshawPreset({
    required this.id,
    required this.nameEn,
    required this.nameBn,
    required this.price,
    required this.maxSpeedKmh,
    required this.accelerationFactor,
    required this.handlingFactor,
    required this.bodyColor,
    required this.hoodColor,
    required this.rearArt,
  });

  static const List<RickshawPreset> presets = [
    RickshawPreset(
      id: 'puran_dhaka_classic',
      nameEn: 'Puran Dhaka Classic',
      nameBn: 'পুরান ঢাকা ক্লাসিক',
      price: 0,
      maxSpeedKmh: 28,
      accelerationFactor: 1.0,
      handlingFactor: 1.0,
      bodyColor: Color(0xFFD32F2F),
      hoodColor: Color(0xFF006A4E),
      rearArt: RearArtStyle.shaplaFlower,
    ),
    RickshawPreset(
      id: 'shonar_bangla',
      nameEn: 'Shonar Bangla Deluxe',
      nameBn: 'সোনার বাংলা ডিলাক্স',
      price: 250,
      maxSpeedKmh: 33,
      accelerationFactor: 1.2,
      handlingFactor: 1.15,
      bodyColor: Color(0xFFFFB800),
      hoodColor: Color(0xFFC62828),
      rearArt: RearArtStyle.tigerBengal,
    ),
    RickshawPreset(
      id: 'rajdhani_express',
      nameEn: 'Rajdhani Express',
      nameBn: 'রাজধানী এক্সপ্রেস',
      price: 600,
      maxSpeedKmh: 38,
      accelerationFactor: 1.38,
      handlingFactor: 1.28,
      bodyColor: Color(0xFF00897B),
      hoodColor: Color(0xFFFF8F00),
      rearArt: RearArtStyle.tajMahal,
    ),
    RickshawPreset(
      id: 'padma_queen',
      nameEn: 'Padma Queen VIP',
      nameBn: 'পদ্মা কুইন ভিআইপি',
      price: 1100,
      maxSpeedKmh: 42,
      accelerationFactor: 1.55,
      handlingFactor: 1.4,
      bodyColor: Color(0xFF6A1B9A),
      hoodColor: Color(0xFFFFD600),
      rearArt: RearArtStyle.villageBoat,
    ),
  ];
}

class RickshawConfig {
  final String presetId;
  final int bodyColorValue;
  final int hoodColorValue;
  final RearArtStyle rearArt;
  final WheelDesign wheelDesign;
  final SeatDesign seatDesign;
  final bool decorativeLights;
  final BellType bellType;
  final int speedUpgradeLevel; // 0..3
  final int brakeUpgradeLevel; // 0..3

  const RickshawConfig({
    this.presetId = 'puran_dhaka_classic',
    this.bodyColorValue = 0xFFD32F2F,
    this.hoodColorValue = 0xFF006A4E,
    this.rearArt = RearArtStyle.shaplaFlower,
    this.wheelDesign = WheelDesign.classicSpoke,
    this.seatDesign = SeatDesign.redRexine,
    this.decorativeLights = true,
    this.bellType = BellType.classicTring,
    this.speedUpgradeLevel = 0,
    this.brakeUpgradeLevel = 0,
  });

  Color get bodyColor => Color(bodyColorValue);
  Color get hoodColor => Color(hoodColorValue);

  RickshawPreset get preset => RickshawPreset.presets.firstWhere(
        (p) => p.id == presetId,
        orElse: () => RickshawPreset.presets.first,
      );

  double get effectiveMaxSpeedKmh =>
      preset.maxSpeedKmh + (speedUpgradeLevel * 3.5);

  double get effectiveAccel =>
      preset.accelerationFactor + (speedUpgradeLevel * 0.12);

  double get effectiveBrake => 1.0 + (brakeUpgradeLevel * 0.2);

  RickshawConfig copyWith({
    String? presetId,
    int? bodyColorValue,
    int? hoodColorValue,
    RearArtStyle? rearArt,
    WheelDesign? wheelDesign,
    SeatDesign? seatDesign,
    bool? decorativeLights,
    BellType? bellType,
    int? speedUpgradeLevel,
    int? brakeUpgradeLevel,
  }) {
    return RickshawConfig(
      presetId: presetId ?? this.presetId,
      bodyColorValue: bodyColorValue ?? this.bodyColorValue,
      hoodColorValue: hoodColorValue ?? this.hoodColorValue,
      rearArt: rearArt ?? this.rearArt,
      wheelDesign: wheelDesign ?? this.wheelDesign,
      seatDesign: seatDesign ?? this.seatDesign,
      decorativeLights: decorativeLights ?? this.decorativeLights,
      bellType: bellType ?? this.bellType,
      speedUpgradeLevel: speedUpgradeLevel ?? this.speedUpgradeLevel,
      brakeUpgradeLevel: brakeUpgradeLevel ?? this.brakeUpgradeLevel,
    );
  }

  Map<String, dynamic> toJson() => {
        'presetId': presetId,
        'bodyColorValue': bodyColorValue,
        'hoodColorValue': hoodColorValue,
        'rearArt': rearArt.index,
        'wheelDesign': wheelDesign.index,
        'seatDesign': seatDesign.index,
        'decorativeLights': decorativeLights,
        'bellType': bellType.index,
        'speedUpgradeLevel': speedUpgradeLevel,
        'brakeUpgradeLevel': brakeUpgradeLevel,
      };

  factory RickshawConfig.fromJson(Map<String, dynamic> json) {
    return RickshawConfig(
      presetId: json['presetId'] as String? ?? 'puran_dhaka_classic',
      bodyColorValue: json['bodyColorValue'] as int? ?? 0xFFD32F2F,
      hoodColorValue: json['hoodColorValue'] as int? ?? 0xFF006A4E,
      rearArt: RearArtStyle.values[json['rearArt'] as int? ?? 2],
      wheelDesign: WheelDesign.values[json['wheelDesign'] as int? ?? 0],
      seatDesign: SeatDesign.values[json['seatDesign'] as int? ?? 0],
      decorativeLights: json['decorativeLights'] as bool? ?? true,
      bellType: BellType.values[json['bellType'] as int? ?? 0],
      speedUpgradeLevel: json['speedUpgradeLevel'] as int? ?? 0,
      brakeUpgradeLevel: json['brakeUpgradeLevel'] as int? ?? 0,
    );
  }
}
