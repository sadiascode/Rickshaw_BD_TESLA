import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:rickshaw_game/models/music_track.dart';

class AudioService {
  final AudioPlayer _musicPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _rainPlayer = AudioPlayer();
  final AudioPlayer _ambiencePlayer = AudioPlayer();

  double _musicVolume = 0.7;
  double _sfxVolume = 0.85;
  bool _isPlayingMusic = false;
  bool _isDucked = false;
  int _currentTrackIndex = 0;

  bool get isPlayingMusic => _isPlayingMusic;
  bool get isDucked => _isDucked;
  int get currentTrackIndex => _currentTrackIndex;
  MusicTrack get currentTrack => MusicTrack.playlist[_currentTrackIndex];

  Future<void> init() async {
    try {
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);
      await _rainPlayer.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer.setVolume(_musicVolume);
      await _sfxPlayer.setVolume(_sfxVolume);
      await _rainPlayer.setVolume(_sfxVolume * 0.45);
    } catch (e) {
      debugPrint('AudioService init note: $e');
    }
  }

  double get _effectiveMusicVolume =>
      _isDucked ? (_musicVolume * 0.22).clamp(0.0, 1.0) : _musicVolume;

  Future<void> setMusicVolume(double vol) async {
    _musicVolume = vol.clamp(0.0, 1.0);
    try {
      await _musicPlayer.setVolume(_effectiveMusicVolume);
    } catch (_) {}
  }

  Future<void> duckMusic(bool duck) async {
    if (_isDucked == duck) return;
    _isDucked = duck;
    try {
      await _musicPlayer.setVolume(_effectiveMusicVolume);
    } catch (_) {}
  }

  Future<void> setSfxVolume(double vol) async {
    _sfxVolume = vol.clamp(0.0, 1.0);
    try {
      await _sfxPlayer.setVolume(_sfxVolume);
      await _rainPlayer.setVolume(_sfxVolume * 0.45);
    } catch (_) {}
  }

  Future<void> playMusic([int? index]) async {
    if (index != null) {
      _currentTrackIndex = index % MusicTrack.playlist.length;
    }
    try {
      await _musicPlayer.stop();
      await _musicPlayer.play(AssetSource(currentTrack.assetPath));
      await _musicPlayer.setVolume(_effectiveMusicVolume);
      _isPlayingMusic = true;
    } catch (e) {
      debugPrint('Music play note: $e');
      _isPlayingMusic = false;
    }
  }

  Future<void> pauseMusic() async {
    try {
      await _musicPlayer.pause();
    } catch (_) {}
    _isPlayingMusic = false;
  }

  Future<void> resumeMusic() async {
    try {
      await _musicPlayer.resume();
      _isPlayingMusic = true;
    } catch (e) {
      debugPrint('Music resume note: $e');
      await playMusic(_currentTrackIndex);
    }
  }

  Future<void> toggleMusic() async {
    if (_isPlayingMusic) {
      await pauseMusic();
    } else {
      await resumeMusic();
    }
  }

  Future<void> nextTrack() async {
    _currentTrackIndex = (_currentTrackIndex + 1) % MusicTrack.playlist.length;
    await playMusic(_currentTrackIndex);
  }

  Future<void> previousTrack() async {
    _currentTrackIndex =
        (_currentTrackIndex - 1 + MusicTrack.playlist.length) %
            MusicTrack.playlist.length;
    await playMusic(_currentTrackIndex);
  }

  Future<void> playSfx(String assetPath) async {
    if (_sfxVolume <= 0.01) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(assetPath));
      await _sfxPlayer.setVolume(_sfxVolume);
    } catch (e) {
      debugPrint('SFX play note: $e');
    }
  }

  Future<void> playBell() => playSfx('audio/sfx_bell.wav');
  Future<void> playBusHorn() => playSfx('audio/sfx_bus_horn.wav');
  Future<void> playCngHorn() => playSfx('audio/sfx_cng_horn.wav');
  Future<void> playCoin() => playSfx('audio/sfx_coin.wav');

  Future<void> setRainAmbience(bool active) async {
    try {
      if (active) {
        await _rainPlayer.play(AssetSource('audio/sfx_rain.wav'));
        await _rainPlayer.setVolume(_sfxVolume * 0.45);
      } else {
        await _rainPlayer.stop();
      }
    } catch (_) {}
  }

  Future<void> setCityAmbience(bool active) async {
    try {
      if (active) {
        await _ambiencePlayer.setReleaseMode(ReleaseMode.loop);
        await _ambiencePlayer.play(AssetSource('audio/sfx_city_ambience.wav'));
        await _ambiencePlayer.setVolume(_sfxVolume * 0.25);
      } else {
        await _ambiencePlayer.stop();
      }
    } catch (_) {}
  }

  void dispose() {
    _musicPlayer.dispose();
    _sfxPlayer.dispose();
    _rainPlayer.dispose();
    _ambiencePlayer.dispose();
  }
}
