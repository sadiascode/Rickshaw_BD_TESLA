import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/models/music_track.dart';
import 'package:rickshaw_game/state/game_providers.dart';

class MusicPlayerScreen extends ConsumerStatefulWidget {
  const MusicPlayerScreen({super.key});

  @override
  ConsumerState<MusicPlayerScreen> createState() => _MusicPlayerScreenState();
}

class _MusicPlayerScreenState extends ConsumerState<MusicPlayerScreen> {
  MusicCollection? _selectedCollection;

  String _collectionLabel(MusicCollection? col, bool isBn) {
    return switch (col) {
      null => isBn ? 'সব গান' : 'All',
      MusicCollection.jamesRock => isBn ? 'জেমস (রক)' : 'James (Rock)',
      MusicCollection.lalonKonnaSumi =>
        isBn ? 'লালন কন্যা সুমি' : 'Lalon Konna Sumi',
      MusicCollection.lokogiti => isBn ? 'লোকগীতি' : 'Lokogiti',
      MusicCollection.baul => isBn ? 'বাউল গান' : 'Baul',
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isBn = ref.watch(settingsProvider).language == AppLanguage.bn;
    final musicUi = ref.watch(musicUiProvider);
    final musicNotifier = ref.read(musicUiProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final currentTrack = MusicTrack.playlist[musicUi.trackIndex];

    final filtered = _selectedCollection == null
        ? MusicTrack.playlist
        : MusicTrack.playlist
            .where((t) => t.collection == _selectedCollection)
            .toList();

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
                      child: Text(
                        '${currentTrack.genreBn} • ${currentTrack.genreEn}',
                        style: const TextStyle(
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
                const SizedBox(height: 16),
                const CircleAvatar(
                  radius: 34,
                  backgroundColor: AppTheme.bdGreen,
                  child: Icon(
                    Icons.music_note_rounded,
                    size: 38,
                    color: AppTheme.rickshawGold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  currentTrack.titleBn,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isBn ? currentTrack.artistBn : currentTrack.artistEn,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.rickshawGold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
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
                const SizedBox(height: 10),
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
          const SizedBox(height: 16),

          // Artist & Genre Filter Chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                null,
                ...MusicCollection.values,
              ].map((col) {
                final selected = _selectedCollection == col;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_collectionLabel(col, isBn)),
                    selected: selected,
                    selectedColor: AppTheme.bdGreen,
                    onSelected: (_) => setState(() => _selectedCollection = col),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          Text(
            isBn
                ? 'বাংলাদেশি গানের সংগ্রহ (শিল্পী ও ধরন অনুযায়ী)'
                : 'Bangladeshi Music Collection (By Artist & Genre)',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.rickshawGold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isBn
                ? 'দ্রষ্টব্য: কপিরাইট সুরক্ষার জন্য জেমস ও লালন কন্যা সুমির প্লেলিস্টে মৌলিক ইন্সট্রুমেন্টাল সুর যুক্ত রয়েছে।'
                : 'Note: Artist collections use original tribute instrumentals unless authorized recordings are provided.',
            style: const TextStyle(fontSize: 11, color: Colors.white60),
          ),
          const SizedBox(height: 10),

          ...filtered.map((t) {
            final globalIndex = MusicTrack.playlist.indexOf(t);
            final active = globalIndex == musicUi.trackIndex;
            return Card(
              child: ListTile(
                leading: Icon(
                  active && musicUi.isPlaying
                      ? Icons.equalizer_rounded
                      : Icons.audiotrack_rounded,
                  color: active ? AppTheme.rickshawGold : Colors.white70,
                ),
                title: Text(
                  t.titleBn,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${isBn ? t.artistBn : t.artistEn} • ${isBn ? t.genreBn : t.genreEn}',
                ),
                trailing: active
                    ? const Chip(
                        label: Text('ON AIR', style: TextStyle(fontSize: 10)),
                        backgroundColor: AppTheme.bdGreen,
                      )
                    : null,
                onTap: () => musicNotifier.playTrack(globalIndex),
              ),
            );
          }),
        ],
      ),
    );
  }
}
