import 'package:flutter/material.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/models/passenger_mission.dart';

class PassengerRequestDialog extends StatelessWidget {
  final PassengerMission mission;
  final AppStrings s;
  final bool isBn;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const PassengerRequestDialog({
    super.key,
    required this.mission,
    required this.s,
    required this.isBn,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardDark.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.rickshawGold, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.65),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppTheme.bdGreen,
                child: Icon(Icons.hail_rounded, color: AppTheme.rickshawGold),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.passengerRequest,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.rickshawGold,
                      ),
                    ),
                    Text(
                      mission.passengerName,
                      style: const TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '"${mission.greetingBn}"',
              style: const TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _InfoRow(s.pickup, mission.pickup.name(isBn)),
          _InfoRow(s.destination, mission.destination.name(isBn)),
          _InfoRow(
            s.distance,
            '${mission.totalDistanceKm.toStringAsFixed(1)} KM',
          ),
          _InfoRow(
            s.estimatedFare,
            '৳${mission.estimatedFare}',
            highlight: true,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Colors.white30),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: onReject,
                  child: Text(s.reject),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.bdGreen,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: onAccept,
                  child: Text(s.acceptRide),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _InfoRow(this.label, this.value, {this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: highlight ? 17 : 13,
              color: highlight ? AppTheme.rickshawGold : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
