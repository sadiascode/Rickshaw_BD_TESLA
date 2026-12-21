import 'package:flutter/material.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/models/passenger_mission.dart';

class NavigationCard extends StatelessWidget {
  final PassengerMission mission;
  final bool isBn;

  const NavigationCard({
    super.key,
    required this.mission,
    required this.isBn,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.rickshawGold.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.navigation_rounded,
            color: AppTheme.rickshawGold,
            size: 22,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${isBn ? "গন্তব্য" : "DESTINATION"}: ${mission.destination.name(isBn).toUpperCase()}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                '${mission.remainingDistanceKm.toStringAsFixed(1)} KM • ${mission.estimatedMinutes} MIN • ৳${mission.estimatedFare}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.rickshawGold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
