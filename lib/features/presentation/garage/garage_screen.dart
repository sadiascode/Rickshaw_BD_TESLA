import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/models/rickshaw_config.dart';
import 'package:rickshaw_game/state/game_providers.dart';

class GarageScreen extends ConsumerWidget {
  const GarageScreen({super.key});

  static const List<Color> _palette = [
    Color(0xFFD32F2F),
    Color(0xFF006A4E),
    Color(0xFFFFB800),
    Color(0xFF1565C0),
    Color(0xFF6A1B9A),
    Color(0xFFE65100),
    Color(0xFF00838F),
    Color(0xFFAD1457),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isBn = ref.watch(settingsProvider).language == AppLanguage.bn;
    final config = ref.watch(rickshawConfigProvider);
    final profile = ref.watch(profileProvider);
    final notifier = ref.read(rickshawConfigProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.rickshawGarage),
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Visual Rickshaw Preview Card
          Container(
            height: 150,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0E2920), Color(0xFF1C140A)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.rickshawGold, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: config.bodyColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: config.hoodColor, width: 6),
                    boxShadow: config.decorativeLights
                        ? [
                            BoxShadow(
                              color: AppTheme.rickshawGold.withValues(alpha: 0.7),
                              blurRadius: 16,
                            ),
                          ]
                        : null,
                  ),
                  child: const Icon(
                    Icons.pedal_bike_rounded,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 20),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isBn ? config.preset.nameBn : config.preset.nameEn,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Max: ${config.effectiveMaxSpeedKmh.round()} KM/H'),
                    Text('Art: ${config.rearArt.name}'),
                    Text('Bell: ${config.bellType.name}'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Body Color
          _SectionTitle(isBn ? 'রিকশার বডি রঙ' : 'Rickshaw Body Color'),
          _ColorRow(
            selectedColor: config.bodyColor,
            colors: _palette,
            onSelect: (c) =>
                notifier.update(config.copyWith(bodyColorValue: c.toARGB32())),
          ),
          const SizedBox(height: 14),

          // Hood Color
          _SectionTitle(isBn ? 'হুডের রঙ' : 'Hood Color'),
          _ColorRow(
            selectedColor: config.hoodColor,
            colors: _palette,
            onSelect: (c) =>
                notifier.update(config.copyWith(hoodColorValue: c.toARGB32())),
          ),
          const SizedBox(height: 14),

          // Rear Panel Artwork
          _SectionTitle(
            isBn ? 'ঐতিহ্যবাহী পেছনের চিত্রকর্ম' : 'Traditional Rear-Panel Art',
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: RearArtStyle.values.map((art) {
              return ChoiceChip(
                label: Text(art.name),
                selected: config.rearArt == art,
                onSelected: (_) =>
                    notifier.update(config.copyWith(rearArt: art)),
                selectedColor: AppTheme.bdGreen,
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // Wheel & Seat & Bell
          _SectionTitle(isBn ? 'চাকা, সিট ও ঘণ্টা' : 'Wheels, Seat & Bell'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  DropdownButtonFormField<WheelDesign>(
                    initialValue: config.wheelDesign,
                    decoration: const InputDecoration(labelText: 'Wheel Design'),
                    items: WheelDesign.values
                        .map((w) =>
                            DropdownMenuItem(value: w, child: Text(w.name)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        notifier.update(config.copyWith(wheelDesign: v));
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<SeatDesign>(
                    initialValue: config.seatDesign,
                    decoration: const InputDecoration(labelText: 'Seat Design'),
                    items: SeatDesign.values
                        .map((s) =>
                            DropdownMenuItem(value: s, child: Text(s.name)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        notifier.update(config.copyWith(seatDesign: v));
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<BellType>(
                    initialValue: config.bellType,
                    decoration: const InputDecoration(labelText: 'Rickshaw Bell'),
                    items: BellType.values
                        .map((b) =>
                            DropdownMenuItem(value: b, child: Text(b.name)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        notifier.update(config.copyWith(bellType: v));
                        ref.read(audioServiceProvider).playBell();
                      }
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      isBn ? 'রঙিন ডেকোরেটিভ লাইট' : 'Decorative Fairy Lights',
                    ),
                    value: config.decorativeLights,
                    onChanged: (v) =>
                        notifier.update(config.copyWith(decorativeLights: v)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Performance Upgrades
          _SectionTitle(isBn ? 'পারফরম্যান্স আপগ্রেড' : 'Rickshaw Upgrades'),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: Text(
                    'Chain & Pedal Boost (Lvl ${config.speedUpgradeLevel}/3)',
                  ),
                  subtitle: const Text('+3.5 KM/H Top Speed & +12% Accel'),
                  trailing: ElevatedButton(
                    onPressed: config.speedUpgradeLevel < 3 &&
                            profile.walletTaka >=
                                (config.speedUpgradeLevel + 1) * 120
                        ? () {
                            final cost = (config.speedUpgradeLevel + 1) * 120;
                            if (ref
                                .read(profileProvider.notifier)
                                .spendTaka(cost)) {
                              notifier.update(config.copyWith(
                                speedUpgradeLevel: config.speedUpgradeLevel + 1,
                              ));
                            }
                          }
                        : null,
                    child: Text(
                      config.speedUpgradeLevel >= 3
                          ? 'MAX'
                          : '৳${(config.speedUpgradeLevel + 1) * 120}',
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(
                    'Hydraulic Brake Kit (Lvl ${config.brakeUpgradeLevel}/3)',
                  ),
                  subtitle: const Text('+20% Braking Power'),
                  trailing: ElevatedButton(
                    onPressed: config.brakeUpgradeLevel < 3 &&
                            profile.walletTaka >=
                                (config.brakeUpgradeLevel + 1) * 100
                        ? () {
                            final cost = (config.brakeUpgradeLevel + 1) * 100;
                            if (ref
                                .read(profileProvider.notifier)
                                .spendTaka(cost)) {
                              notifier.update(config.copyWith(
                                brakeUpgradeLevel: config.brakeUpgradeLevel + 1,
                              ));
                            }
                          }
                        : null,
                    child: Text(
                      config.brakeUpgradeLevel >= 3
                          ? 'MAX'
                          : '৳${(config.brakeUpgradeLevel + 1) * 100}',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: AppTheme.rickshawGold,
        ),
      ),
    );
  }
}

class _ColorRow extends StatelessWidget {
  final Color selectedColor;
  final List<Color> colors;
  final ValueChanged<Color> onSelect;

  const _ColorRow({
    required this.selectedColor,
    required this.colors,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: colors.map((c) {
        final selected = c.toARGB32() == selectedColor.toARGB32();
        return GestureDetector(
          onTap: () => onSelect(c),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? AppTheme.rickshawGold : Colors.white24,
                width: selected ? 3.5 : 1.5,
              ),
            ),
            child: selected
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : null,
          ),
        );
      }).toList(),
    );
  }
}
