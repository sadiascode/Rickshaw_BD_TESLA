import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/core/theme/app_theme.dart';
import 'package:rickshaw_game/models/music_track.dart';
import 'package:rickshaw_game/state/game_providers.dart';

class MiniMusicPlayer extends ConsumerStatefulWidget {
  const MiniMusicPlayer({super.key});

  @override
  ConsumerState<MiniMusicPlayer> createState() => _MiniMusicPlayerState();
}

class _MiniMusicPlayerState extends ConsumerState<MiniMusicPlayer> {
  bool _showVolume = false;

  @override
  Widget build(BuildContext context) {
    final musicUi = ref.watch(musicUiProvider);
    final musicNotifier = ref.read(musicUiProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final isBn = settings.language == AppLanguage.bn;
    final track = MusicTrack.playlist[musicUi.trackIndex];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.rickshawGold.withValues(alpha: 0.65),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                musicUi.isPlaying ? Icons.graphic_eq : Icons.music_note_rounded,
                size: 16,
                color: AppTheme.rickshawGold,
              ),
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 132),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      track.titleBn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      isBn ? track.artistBn : track.artistEn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        color: AppTheme.rickshawGold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              _MiniBtn(
                icon: Icons.skip_previous_rounded,
                onTap: musicNotifier.previous,
              ),
              _MiniBtn(
                icon: musicUi.isPlaying
                    ? Icons.pause_circle_filled_rounded
                    : Icons.play_circle_filled_rounded,
                color: AppTheme.rickshawGold,
                size: 24,
                onTap: musicNotifier.toggle,
              ),
              _MiniBtn(
                icon: Icons.skip_next_rounded,
                onTap: musicNotifier.next,
              ),
              _MiniBtn(
                icon: _showVolume
                    ? Icons.volume_up_rounded
                    : Icons.volume_down_rounded,
                onTap: () => setState(() => _showVolume = !_showVolume),
              ),
            ],
          ),
          if (_showVolume)
            SizedBox(
              width: 210,
              height: 26,
              child: Slider(
                value: settings.musicVolume,
                activeColor: AppTheme.rickshawGold,
                onChanged: (v) =>
                    ref.read(settingsProvider.notifier).setMusicVolume(v),
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final double size;

  const _MiniBtn({
    required this.icon,
    required this.onTap,
    this.color = Colors.white,
    this.size = 20,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: Icon(icon, size: size, color: color),
      ),
    );
  }
}
