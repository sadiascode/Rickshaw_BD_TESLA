import 'package:flutter/material.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';

class RideCompleteDialog extends StatelessWidget {
  final AppStrings s;
  final String pickupName;
  final String destinationName;
  final double distanceKm;
  final int fare;
  final int bonus;
  final VoidCallback onContinue;

  const RideCompleteDialog({
    super.key,
    required this.s,
    required this.pickupName,
    required this.destinationName,
    required this.distanceKm,
    required this.fare,
    required this.bonus,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final total = fare + bonus;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.rickshawGold, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 48,
            color: AppTheme.bdGreenLight,
          ),
          const SizedBox(height: 8),
          Text(
            s.rideComplete,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppTheme.rickshawGold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$pickupName → $destinationName (${distanceKm.toStringAsFixed(1)} KM)',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
          const Divider(height: 22),
          _Row(s.fare, '৳$fare'),
          _Row(s.bonus, '৳$bonus'),
          const SizedBox(height: 6),
          _Row(s.totalEarnings, '৳$total', isTotal: true),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onContinue,
              child: Text(s.continueDriving),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  const _Row(this.label, this.value, {this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 13,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 20 : 14,
              fontWeight: FontWeight.bold,
              color: isTotal ? AppTheme.rickshawGold : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
