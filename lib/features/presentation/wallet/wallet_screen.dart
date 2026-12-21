import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/state/game_providers.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isBn = ref.watch(settingsProvider).language == AppLanguage.bn;
    final profile = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(title: Text(s.wallet)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.bdGreen, AppTheme.bdGreenDark],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.rickshawGold, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBn ? 'বর্তমান ব্যালেন্স' : 'Wallet Balance',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  '৳${profile.walletTaka}',
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.rickshawGold,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${isBn ? "আজকের আয়" : "Daily Earnings"}: ৳${profile.dailyEarnings}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${isBn ? "মোট আয়" : "Total"}: ৳${profile.totalEarnings}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isBn ? 'ট্রিপের ইতিহাস' : 'Ride History',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.rickshawGold,
            ),
          ),
          const SizedBox(height: 8),
          if (profile.rideHistory.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  isBn
                      ? 'এখনো কোনো ট্রিপ নেই। যাত্রী তুলে আয় শুরু করুন!'
                      : 'No rides completed yet. Pick up passengers to earn Taka!',
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            )
          else
            ...profile.rideHistory.map(
              (r) => Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppTheme.bdGreen,
                    child: Icon(Icons.directions_bike, color: Colors.white),
                  ),
                  title: Text('${r.pickupName} → ${r.destinationName}'),
                  subtitle: Text(
                    '${r.distanceKm.toStringAsFixed(1)} KM • Fare ৳${r.fare} + Bonus ৳${r.bonus}',
                  ),
                  trailing: Text(
                    '+৳${r.total}',
                    style: const TextStyle(
                      color: AppTheme.rickshawGold,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
