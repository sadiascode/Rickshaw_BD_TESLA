import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/state/game_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isBn = ref.watch(settingsProvider).language == AppLanguage.bn;
    final profile = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(title: Text(s.profile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: AppTheme.bdGreen,
                    child: Icon(Icons.person, size: 36, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.driverName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Level ${profile.level} • ${profile.coins} Coins',
                          style: const TextStyle(color: AppTheme.rickshawGold),
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: (profile.xp / profile.xpForNextLevel)
                              .clamp(0.0, 1.0),
                          backgroundColor: Colors.white12,
                          color: AppTheme.rickshawGold,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'XP: ${profile.xp} / ${profile.xpForNextLevel}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: isBn ? 'মোট ট্রিপ' : 'Total Rides',
                  value: '${profile.totalRides}',
                  icon: Icons.directions_bike,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: isBn ? 'মোট দূরত্ব' : 'Distance',
                  value: '${profile.totalDistanceKm.toStringAsFixed(1)} KM',
                  icon: Icons.route,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            isBn ? 'দৈনিক মিশন' : 'Daily Missions',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.rickshawGold,
            ),
          ),
          const SizedBox(height: 8),
          ...profile.dailyMissions.map(
            (m) => Card(
              child: ListTile(
                title: Text(isBn ? m.titleBn : m.titleEn),
                subtitle: Text(
                  '${m.progressCount} / ${m.targetCount} • Reward: ৳${m.rewardTaka}',
                ),
                trailing: m.claimed
                    ? const Icon(Icons.check_circle, color: AppTheme.bdGreenLight)
                    : ElevatedButton(
                        onPressed: m.isCompleted
                            ? () => ref
                                .read(profileProvider.notifier)
                                .claimDailyMission(m.id)
                            : null,
                        child: Text(isBn ? 'নিন' : 'Claim'),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isBn ? 'অর্জনসমূহ' : 'Achievements',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.rickshawGold,
            ),
          ),
          const SizedBox(height: 8),
          if (profile.achievements.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  isBn
                      ? 'প্রথম রাইড শেষ করে অর্জন আনলক করুন!'
                      : 'Complete your first passenger ride to unlock achievements!',
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: profile.achievements
                  .map(
                    (a) => Chip(
                      avatar: const Icon(
                        Icons.emoji_events,
                        color: AppTheme.rickshawGold,
                        size: 18,
                      ),
                      label: Text(a),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.rickshawGold),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
