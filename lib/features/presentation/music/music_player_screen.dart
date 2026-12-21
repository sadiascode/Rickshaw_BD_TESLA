import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/models/music_track.dart';
import 'package:rickshaw_game/state/game_providers.dart';

class MusicPlayerScreen extends ConsumerWidget {
  const MusicPlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isBn = ref.watch(settingsProvider).language == AppLanguage.bn;
    final musicUi = ref.watch(musicUiProvider);
    final musicNotifier = ref.read(musicUiProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final currentTrack = MusicTrack.playlist[musicUi.trackIndex];

    return Scaffold(
      appBar: AppBar(title: Text(s.music)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Radio-style player card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF28113B), Color(0xFF0E2920)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.rickshawGold, width: 1.5),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.bdRed,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'FM 98.4 DHAKA • NOW PLAYING',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Icon(
                      musicUi.isPlaying ? Icons.graphic_eq : Icons.radio,
                      color: AppTheme.rickshawGold,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: AppTheme.bdGreen,
                  child: Icon(
                    Icons.music_note_rounded,
                    size: 40,
                    color: AppTheme.rickshawGold,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  isBn ? currentTrack.titleBn : currentTrack.titleEn,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${currentTrack.artist} • ${currentTrack.category}',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      iconSize: 30,
                      onPressed: musicNotifier.previous,
                      icon: const Icon(Icons.skip_previous_rounded),
                    ),
                    const SizedBox(width: 18),
                    IconButton.filled(
                      iconSize: 42,
                      style: IconButton.styleFrom(
                        backgroundColor: AppTheme.rickshawGold,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: musicNotifier.toggle,
                      icon: Icon(
                        musicUi.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                    ),
                    const SizedBox(width: 18),
                    IconButton.filledTonal(
                      iconSize: 30,
                      onPressed: musicNotifier.next,
                      icon: const Icon(Icons.skip_next_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.volume_down, size: 18),
                    Expanded(
                      child: Slider(
                        value: settings.musicVolume,
                        onChanged: (v) => ref
                            .read(settingsProvider.notifier)
                            .setMusicVolume(v),
                      ),
                    ),
                    const Icon(Icons.volume_up, size: 18),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isBn ? 'বাংলা প্লেলিস্ট' : 'Bangladeshi Playlist',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.rickshawGold,
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(MusicTrack.playlist.length, (i) {
            final t = MusicTrack.playlist[i];
            final active = i == musicUi.trackIndex;
            return Card(
              child: ListTile(
                leading: Icon(
                  active && musicUi.isPlaying
                      ? Icons.equalizer_rounded
                      : Icons.audiotrack_rounded,
                  color: active ? AppTheme.rickshawGold : Colors.white70,
                ),
                title: Text(isBn ? t.titleBn : t.titleEn),
                subtitle: Text('${t.category} • ${t.artist}'),
                trailing: active
                    ? const Chip(
                        label: Text('ON AIR', style: TextStyle(fontSize: 10)),
                        backgroundColor: AppTheme.bdGreen,
                      )
                    : null,
                onTap: () => musicNotifier.playTrack(i),
              ),
            );
          }),
        ],
      ),
    );
  }
}
