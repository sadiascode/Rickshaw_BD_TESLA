import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/models/rickshaw_config.dart';
import 'package:rickshaw_game/state/game_providers.dart';

class RickshawSelectScreen extends ConsumerWidget {
  const RickshawSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isBn = ref.watch(settingsProvider).language == AppLanguage.bn;
    final profile = ref.watch(profileProvider);
    final config = ref.watch(rickshawConfigProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.selectRickshaw),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '৳${profile.walletTaka}',
                style: const TextStyle(
                  color: AppTheme.rickshawGold,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: RickshawPreset.presets.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final preset = RickshawPreset.presets[index];
          final unlocked = profile.unlockedRickshaws.contains(preset.id);
          final selected = config.presetId == preset.id;

          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: selected
                    ? AppTheme.rickshawGold
                    : Colors.white.withValues(alpha: 0.12),
                width: selected ? 2 : 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: preset.bodyColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: preset.hoodColor, width: 3),
                    ),
                    child: Icon(
                      Icons.pedal_bike_rounded,
                      size: 38,
                      color: preset.bodyColor,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isBn ? preset.nameBn : preset.nameEn,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Max Speed: ${preset.maxSpeedKmh.round()} KM/H • Accel: ${(preset.accelerationFactor * 100).round()}%',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (selected)
                          Chip(
                            label: Text(isBn ? 'নির্বাচিত' : 'SELECTED'),
                            backgroundColor: AppTheme.bdGreen,
                            visualDensity: VisualDensity.compact,
                          )
                        else if (unlocked)
                          ElevatedButton(
                            onPressed: () {
                              ref
                                  .read(rickshawConfigProvider.notifier)
                                  .selectPreset(preset);
                            },
                            child: Text(isBn ? 'বেছে নিন' : 'Select'),
                          )
                        else
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.rickshawOrange,
                            ),
                            onPressed: profile.walletTaka >= preset.price
                                ? () {
                                    ref
                                        .read(profileProvider.notifier)
                                        .unlockRickshaw(preset.id, preset.price);
                                    ref
                                        .read(rickshawConfigProvider.notifier)
                                        .selectPreset(preset);
                                  }
                                : null,
                            icon: const Icon(Icons.lock_open_rounded, size: 18),
                            label: Text('৳${preset.price}'),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
