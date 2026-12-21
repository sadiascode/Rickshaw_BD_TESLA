class RideHistoryEntry {
  final String id;
  final String pickupName;
  final String destinationName;
  final double distanceKm;
  final int fare;
  final int bonus;
  final DateTime timestamp;

  const RideHistoryEntry({
    required this.id,
    required this.pickupName,
    required this.destinationName,
    required this.distanceKm,
    required this.fare,
    required this.bonus,
    required this.timestamp,
  });

  int get total => fare + bonus;

  Map<String, dynamic> toJson() => {
        'id': id,
        'pickupName': pickupName,
        'destinationName': destinationName,
        'distanceKm': distanceKm,
        'fare': fare,
        'bonus': bonus,
        'timestamp': timestamp.toIso8601String(),
      };

  factory RideHistoryEntry.fromJson(Map<String, dynamic> json) {
    return RideHistoryEntry(
      id: json['id'] as String,
      pickupName: json['pickupName'] as String,
      destinationName: json['destinationName'] as String,
      distanceKm: (json['distanceKm'] as num).toDouble(),
      fare: json['fare'] as int,
      bonus: json['bonus'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

class DailyMission {
  final String id;
  final String titleEn;
  final String titleBn;
  final int targetCount;
  final int progressCount;
  final int rewardTaka;
  final bool claimed;

  const DailyMission({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    required this.targetCount,
    required this.progressCount,
    required this.rewardTaka,
    this.claimed = false,
  });

  bool get isCompleted => progressCount >= targetCount;

  DailyMission copyWith({int? progressCount, bool? claimed}) {
    return DailyMission(
      id: id,
      titleEn: titleEn,
      titleBn: titleBn,
      targetCount: targetCount,
      progressCount: progressCount ?? this.progressCount,
      rewardTaka: rewardTaka,
      claimed: claimed ?? this.claimed,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleEn': titleEn,
        'titleBn': titleBn,
        'targetCount': targetCount,
        'progressCount': progressCount,
        'rewardTaka': rewardTaka,
        'claimed': claimed,
      };

  factory DailyMission.fromJson(Map<String, dynamic> json) {
    return DailyMission(
      id: json['id'] as String,
      titleEn: json['titleEn'] as String,
      titleBn: json['titleBn'] as String,
      targetCount: json['targetCount'] as int,
      progressCount: json['progressCount'] as int,
      rewardTaka: json['rewardTaka'] as int,
      claimed: json['claimed'] as bool? ?? false,
    );
  }

  static List<DailyMission> defaults() => const [
        DailyMission(
          id: 'dm_rides_3',
          titleEn: 'Complete 3 Passenger Rides',
          titleBn: '৩টি যাত্রী ট্রিপ সম্পন্ন করুন',
          targetCount: 3,
          progressCount: 0,
          rewardTaka: 120,
        ),
        DailyMission(
          id: 'dm_dist_5',
          titleEn: 'Drive 5 KM across Dhaka',
          titleBn: 'ঢাকার রাস্তায় ৫ কিমি চালান',
          targetCount: 5,
          progressCount: 0,
          rewardTaka: 100,
        ),
        DailyMission(
          id: 'dm_safe_ride',
          titleEn: 'Complete a Zero-Crash Ride',
          titleBn: 'দুর্ঘটনা ছাড়া ১টি ট্রিপ শেষ করুন',
          targetCount: 1,
          progressCount: 0,
          rewardTaka: 80,
        ),
      ];
}

class PlayerProfile {
  final String driverName;
  final int walletTaka;
  final int dailyEarnings;
  final int totalEarnings;
  final int xp;
  final int level;
  final int coins;
  final int totalRides;
  final double totalDistanceKm;
  final List<String> unlockedRickshaws;
  final List<String> unlockedLocations;
  final List<String> achievements;
  final List<RideHistoryEntry> rideHistory;
  final List<DailyMission> dailyMissions;

  const PlayerProfile({
    this.driverName = 'রফিক ভাই (Rafiq)',
    this.walletTaka = 350,
    this.dailyEarnings = 0,
    this.totalEarnings = 350,
    this.xp = 0,
    this.level = 1,
    this.coins = 50,
    this.totalRides = 0,
    this.totalDistanceKm = 0.0,
    this.unlockedRickshaws = const ['puran_dhaka_classic'],
    this.unlockedLocations = const ['new_market', 'dhanmondi', 'old_dhaka', 'farmgate'],
    this.achievements = const [],
    this.rideHistory = const [],
    this.dailyMissions = const [],
  });

  int get xpForNextLevel => level * 200;

  PlayerProfile copyWith({
    String? driverName,
    int? walletTaka,
    int? dailyEarnings,
    int? totalEarnings,
    int? xp,
    int? level,
    int? coins,
    int? totalRides,
    double? totalDistanceKm,
    List<String>? unlockedRickshaws,
    List<String>? unlockedLocations,
    List<String>? achievements,
    List<RideHistoryEntry>? rideHistory,
    List<DailyMission>? dailyMissions,
  }) {
    return PlayerProfile(
      driverName: driverName ?? this.driverName,
      walletTaka: walletTaka ?? this.walletTaka,
      dailyEarnings: dailyEarnings ?? this.dailyEarnings,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      coins: coins ?? this.coins,
      totalRides: totalRides ?? this.totalRides,
      totalDistanceKm: totalDistanceKm ?? this.totalDistanceKm,
      unlockedRickshaws: unlockedRickshaws ?? this.unlockedRickshaws,
      unlockedLocations: unlockedLocations ?? this.unlockedLocations,
      achievements: achievements ?? this.achievements,
      rideHistory: rideHistory ?? this.rideHistory,
      dailyMissions: dailyMissions ?? this.dailyMissions,
    );
  }

  Map<String, dynamic> toJson() => {
        'driverName': driverName,
        'walletTaka': walletTaka,
        'dailyEarnings': dailyEarnings,
        'totalEarnings': totalEarnings,
        'xp': xp,
        'level': level,
        'coins': coins,
        'totalRides': totalRides,
        'totalDistanceKm': totalDistanceKm,
        'unlockedRickshaws': unlockedRickshaws,
        'unlockedLocations': unlockedLocations,
        'achievements': achievements,
        'rideHistory': rideHistory.map((e) => e.toJson()).toList(),
        'dailyMissions': dailyMissions.map((e) => e.toJson()).toList(),
      };

  factory PlayerProfile.fromJson(Map<String, dynamic> json) {
    final missionsRaw = json['dailyMissions'] as List<dynamic>?;
    return PlayerProfile(
      driverName: json['driverName'] as String? ?? 'রফিক ভাই (Rafiq)',
      walletTaka: json['walletTaka'] as int? ?? 350,
      dailyEarnings: json['dailyEarnings'] as int? ?? 0,
      totalEarnings: json['totalEarnings'] as int? ?? 350,
      xp: json['xp'] as int? ?? 0,
      level: json['level'] as int? ?? 1,
      coins: json['coins'] as int? ?? 50,
      totalRides: json['totalRides'] as int? ?? 0,
      totalDistanceKm: (json['totalDistanceKm'] as num?)?.toDouble() ?? 0.0,
      unlockedRickshaws: List<String>.from(
        json['unlockedRickshaws'] as List<dynamic>? ?? ['puran_dhaka_classic'],
      ),
      unlockedLocations: List<String>.from(
        json['unlockedLocations'] as List<dynamic>? ??
            ['new_market', 'dhanmondi', 'old_dhaka', 'farmgate'],
      ),
      achievements: List<String>.from(json['achievements'] as List<dynamic>? ?? []),
      rideHistory: (json['rideHistory'] as List<dynamic>? ?? [])
          .map((e) => RideHistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      dailyMissions: missionsRaw == null || missionsRaw.isEmpty
          ? DailyMission.defaults()
          : missionsRaw
              .map((e) => DailyMission.fromJson(e as Map<String, dynamic>))
              .toList(),
    );
  }
}
