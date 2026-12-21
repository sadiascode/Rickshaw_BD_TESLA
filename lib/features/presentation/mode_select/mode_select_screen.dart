import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rickshaw_game/core/constants/dhaka_locations.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/features/presentation/gameplay/gameplay_screen.dart';
import 'package:rickshaw_game/models/game_mode.dart';
import 'package:rickshaw_game/models/weather_time.dart';
import 'package:rickshaw_game/state/game_providers.dart';

class ModeSelectScreen extends ConsumerWidget {
  const ModeSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final profile = ref.watch(profileProvider);
    final selectedLocId = ref.watch(selectedLocationProvider);
    final isBn = settings.language == AppLanguage.bn;

    return Scaffold(
      appBar: AppBar(title: Text(s.selectMode)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Starting Dhaka area picker
          Text(
            isBn ? 'ঢাকার এলাকা বেছে নিন' : 'Starting Dhaka Area',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.rickshawGold,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: DhakaLocations.all.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final loc = DhakaLocations.all[index];
                final unlocked = profile.unlockedLocations.contains(loc.id);
                final selected = loc.id == selectedLocId;
                return ChoiceChip(
                  label: Text(
                    unlocked
                        ? loc.name(isBn)
                        : '${loc.name(isBn)} (Lvl ${loc.unlockLevel})',
                  ),
                  selected: selected,
                  onSelected: unlocked
                      ? (_) => ref
                          .read(selectedLocationProvider.notifier)
                          .setLocation(loc.id)
                      : null,
                  selectedColor: AppTheme.bdGreen,
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Time & Weather quick chips
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<TimeOfDayMode>(
                  initialValue: settings.timeOfDay,
                  decoration: InputDecoration(
                    labelText: s.timeOfDay,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppTheme.cardDark,
                  ),
                  items: TimeOfDayMode.values
                      .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(t.name.toUpperCase()),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      ref.read(settingsProvider.notifier).setTimeOfDay(v);
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<WeatherMode>(
                  initialValue: settings.weather,
                  decoration: InputDecoration(
                    labelText: s.weather,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppTheme.cardDark,
                  ),
                  items: WeatherMode.values
                      .map((w) => DropdownMenuItem(
                            value: w,
                            child: Text(w.name.toUpperCase()),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      ref.read(settingsProvider.notifier).setWeather(v);
                    }
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          _ModeCard(
            title: s.careerMode,
            description: s.careerDesc,
            icon: Icons.work_history_rounded,
            color: AppTheme.bdGreen,
            badge: isBn ? 'জনপ্রিয়' : 'POPULAR',
            onStart: () {
              ref.read(selectedModeProvider.notifier).setMode(GameMode.career);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GameplayScreen()),
              );
            },
          ),
          const SizedBox(height: 14),
          _ModeCard(
            title: s.freeRide,
            description: s.freeRideDesc,
            icon: Icons.explore_rounded,
            color: const Color(0xFF0277BD),
            badge: isBn ? 'রিল্যাক্স' : 'OPEN ROAD',
            onStart: () {
              ref.read(selectedModeProvider.notifier).setMode(GameMode.freeRide);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GameplayScreen()),
              );
            },
          ),
          const SizedBox(height: 14),
          _ModeCard(
            title: s.challengeMode,
            description: s.challengeDesc,
            icon: Icons.timer_rounded,
            color: AppTheme.bdRed,
            badge: isBn ? 'বোনাস ২x' : '2X BONUS',
            onStart: () {
              ref
                  .read(selectedModeProvider.notifier)
                  .setMode(GameMode.challenge);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GameplayScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String badge;
  final VoidCallback onStart;

  const _ModeCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.badge,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onStart,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color),
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            badge,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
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
    );
  }
}
