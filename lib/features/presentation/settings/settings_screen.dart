import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/models/game_settings.dart';
import 'package:rickshaw_game/models/weather_time.dart';
import 'package:rickshaw_game/state/game_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.languageLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.rickshawGold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<AppLanguage>(
                    segments: const [
                      ButtonSegment(
                        value: AppLanguage.en,
                        label: Text('English'),
                      ),
                      ButtonSegment(
                        value: AppLanguage.bn,
                        label: Text('বাংলা (Bangla)'),
                      ),
                    ],
                    selected: {settings.language},
                    onSelectionChanged: (set) => notifier.setLanguage(set.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.graphicsQuality,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.rickshawGold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<GraphicsQuality>(
                    segments: const [
                      ButtonSegment(value: GraphicsQuality.low, label: Text('Low')),
                      ButtonSegment(value: GraphicsQuality.medium, label: Text('Medium')),
                      ButtonSegment(value: GraphicsQuality.high, label: Text('High')),
                    ],
                    selected: {settings.graphicsQuality},
                    onSelectionChanged: (set) => notifier.setGraphics(set.first),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.timeOfDay,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<TimeOfDayMode>(
                    segments: const [
                      ButtonSegment(value: TimeOfDayMode.morning, label: Text('Morn')),
                      ButtonSegment(value: TimeOfDayMode.day, label: Text('Day')),
                      ButtonSegment(value: TimeOfDayMode.evening, label: Text('Eve')),
                      ButtonSegment(value: TimeOfDayMode.night, label: Text('Night')),
                    ],
                    selected: {settings.timeOfDay},
                    onSelectionChanged: (set) => notifier.setTimeOfDay(set.first),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.weather,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<WeatherMode>(
                    segments: const [
                      ButtonSegment(value: WeatherMode.clear, label: Text('Clear')),
                      ButtonSegment(value: WeatherMode.rainy, label: Text('Rainy 🌧️')),
                    ],
                    selected: {settings.weather},
                    onSelectionChanged: (set) => notifier.setWeather(set.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.musicVolume),
                      Text('${(settings.musicVolume * 100).round()}%'),
                    ],
                  ),
                  Slider(
                    value: settings.musicVolume,
                    onChanged: notifier.setMusicVolume,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.sfxVolume),
                      Text('${(settings.sfxVolume * 100).round()}%'),
                    ],
                  ),
                  Slider(
                    value: settings.sfxVolume,
                    onChanged: notifier.setSfxVolume,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(s.voiceNav),
                    subtitle: const Text('bn-BD Text-to-Speech + Subtitle'),
                    value: settings.voiceNavigationEnabled,
                    onChanged: notifier.setVoiceNav,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(s.gpsMode),
                    subtitle: const Text(
                      'Optional real GPS telemetry (fictional missions stay separate)',
                    ),
                    value: settings.realWorldGpsEnabled,
                    onChanged: notifier.setRealWorldGps,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
