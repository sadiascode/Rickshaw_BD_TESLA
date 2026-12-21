import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rickshaw_game/core/constants/dhaka_locations.dart';
import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/models/game_mode.dart';
import 'package:rickshaw_game/models/game_settings.dart';
import 'package:rickshaw_game/models/player_profile.dart';
import 'package:rickshaw_game/models/rickshaw_config.dart';
import 'package:rickshaw_game/models/weather_time.dart';
import 'package:rickshaw_game/services/audio_service.dart';
import 'package:rickshaw_game/services/gps_service.dart';
import 'package:rickshaw_game/services/storage_service.dart';
import 'package:rickshaw_game/services/voice_nav_service.dart';

final storageServiceProvider = Provider<StorageService>((ref) => StorageService());
final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  service.init();
  ref.onDispose(service.dispose);
  return service;
});
final voiceNavServiceProvider = Provider<VoiceNavService>((ref) => VoiceNavService());
final gpsServiceProvider = Provider<GpsService>((ref) => GpsService());

class ProfileNotifier extends Notifier<PlayerProfile> {
  @override
  PlayerProfile build() {
    _load();
    return PlayerProfile(dailyMissions: DailyMission.defaults());
  }

  Future<void> _load() async {
    final loaded = await ref.read(storageServiceProvider).loadProfile();
    state = loaded;
  }

  Future<void> _save() async {
    await ref.read(storageServiceProvider).saveProfile(state);
  }

  void completeRide({
    required String pickupName,
    required String destinationName,
    required double distanceKm,
    required int fare,
    required int bonus,
    required bool zeroCrash,
  }) {
    final total = fare + bonus;
    var newXp = state.xp + 35 + (distanceKm * 10).round();
    var newLevel = state.level;
    while (newXp >= newLevel * 200) {
      newXp -= newLevel * 200;
      newLevel++;
    }

    final unlockedLocs = List<String>.from(state.unlockedLocations);
    for (final loc in DhakaLocations.all) {
      if (newLevel >= loc.unlockLevel && !unlockedLocs.contains(loc.id)) {
        unlockedLocs.add(loc.id);
      }
    }

    final updatedMissions = state.dailyMissions.map((m) {
      if (m.id == 'dm_rides_3') {
        return m.copyWith(progressCount: (m.progressCount + 1).clamp(0, m.targetCount));
      } else if (m.id == 'dm_dist_5') {
        final addKm = distanceKm.round().clamp(1, m.targetCount);
        return m.copyWith(
          progressCount: (m.progressCount + addKm).clamp(0, m.targetCount),
        );
      } else if (m.id == 'dm_safe_ride' && zeroCrash) {
        return m.copyWith(progressCount: m.targetCount);
      }
      return m;
    }).toList();

    final achievements = List<String>.from(state.achievements);
    if (state.totalRides == 0 && !achievements.contains('First Dhaka Ride')) {
      achievements.add('First Dhaka Ride');
    }
    if (state.totalRides + 1 >= 5 && !achievements.contains('Dhaka Navigator')) {
      achievements.add('Dhaka Navigator');
    }
    if (zeroCrash && !achievements.contains('Smooth Operator')) {
      achievements.add('Smooth Operator');
    }

    final entry = RideHistoryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      pickupName: pickupName,
      destinationName: destinationName,
      distanceKm: distanceKm,
      fare: fare,
      bonus: bonus,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      walletTaka: state.walletTaka + total,
      dailyEarnings: state.dailyEarnings + total,
      totalEarnings: state.totalEarnings + total,
      xp: newXp,
      level: newLevel,
      coins: state.coins + 10 + (bonus > 0 ? 5 : 0),
      totalRides: state.totalRides + 1,
      totalDistanceKm: state.totalDistanceKm + distanceKm,
      unlockedLocations: unlockedLocs,
      achievements: achievements,
      rideHistory: [entry, ...state.rideHistory].take(30).toList(),
      dailyMissions: updatedMissions,
    );
    _save();
  }

  void addDistanceOnly(double km) {
    state = state.copyWith(totalDistanceKm: state.totalDistanceKm + km);
    _save();
  }

  bool spendTaka(int amount) {
    if (state.walletTaka < amount) return false;
    state = state.copyWith(walletTaka: state.walletTaka - amount);
    _save();
    return true;
  }

  void unlockRickshaw(String presetId, int price) {
    if (state.unlockedRickshaws.contains(presetId)) return;
    if (state.walletTaka < price) return;
    state = state.copyWith(
      walletTaka: state.walletTaka - price,
      unlockedRickshaws: [...state.unlockedRickshaws, presetId],
    );
    _save();
  }

  void claimDailyMission(String missionId) {
    final idx = state.dailyMissions.indexWhere((m) => m.id == missionId);
    if (idx == -1) return;
    final mission = state.dailyMissions[idx];
    if (!mission.isCompleted || mission.claimed) return;

    final updated = List<DailyMission>.from(state.dailyMissions);
    updated[idx] = mission.copyWith(claimed: true);
    state = state.copyWith(
      walletTaka: state.walletTaka + mission.rewardTaka,
      dailyEarnings: state.dailyEarnings + mission.rewardTaka,
      totalEarnings: state.totalEarnings + mission.rewardTaka,
      dailyMissions: updated,
    );
    _save();
  }

  void updateDriverName(String name) {
    if (name.trim().isEmpty) return;
    state = state.copyWith(driverName: name.trim());
    _save();
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, PlayerProfile>(
  ProfileNotifier.new,
);

class RickshawConfigNotifier extends Notifier<RickshawConfig> {
  @override
  RickshawConfig build() {
    _load();
    return const RickshawConfig();
  }

  Future<void> _load() async {
    state = await ref.read(storageServiceProvider).loadRickshawConfig();
  }

  void update(RickshawConfig next) {
    state = next;
    ref.read(storageServiceProvider).saveRickshawConfig(next);
  }

  void selectPreset(RickshawPreset preset) {
    update(state.copyWith(
      presetId: preset.id,
      bodyColorValue: preset.bodyColor.toARGB32(),
      hoodColorValue: preset.hoodColor.toARGB32(),
      rearArt: preset.rearArt,
    ));
  }
}

final rickshawConfigProvider =
    NotifierProvider<RickshawConfigNotifier, RickshawConfig>(
  RickshawConfigNotifier.new,
);

class SettingsNotifier extends Notifier<GameSettings> {
  @override
  GameSettings build() {
    _load();
    return const GameSettings();
  }

  Future<void> _load() async {
    final loaded = await ref.read(storageServiceProvider).loadSettings();
    state = loaded;
    final audio = ref.read(audioServiceProvider);
    await audio.setMusicVolume(loaded.musicVolume);
    await audio.setSfxVolume(loaded.sfxVolume);
  }

  void update(GameSettings next) {
    state = next;
    ref.read(storageServiceProvider).saveSettings(next);
  }

  void setLanguage(AppLanguage lang) => update(state.copyWith(language: lang));
  void setGraphics(GraphicsQuality q) => update(state.copyWith(graphicsQuality: q));
  void setTimeOfDay(TimeOfDayMode t) => update(state.copyWith(timeOfDay: t));
  void setWeather(WeatherMode w) => update(state.copyWith(weather: w));
  void setVoiceNav(bool v) => update(state.copyWith(voiceNavigationEnabled: v));
  void setRealWorldGps(bool v) => update(state.copyWith(realWorldGpsEnabled: v));
  void setMusicVolume(double v) {
    ref.read(audioServiceProvider).setMusicVolume(v);
    update(state.copyWith(musicVolume: v));
  }

  void setSfxVolume(double v) {
    ref.read(audioServiceProvider).setSfxVolume(v);
    update(state.copyWith(sfxVolume: v));
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, GameSettings>(
  SettingsNotifier.new,
);

final stringsProvider = Provider<AppStrings>((ref) {
  final lang = ref.watch(settingsProvider.select((s) => s.language));
  return AppStrings(lang);
});

class SelectedModeNotifier extends Notifier<GameMode> {
  @override
  GameMode build() => GameMode.career;
  void setMode(GameMode mode) => state = mode;
}

final selectedModeProvider = NotifierProvider<SelectedModeNotifier, GameMode>(
  SelectedModeNotifier.new,
);

class SelectedLocationNotifier extends Notifier<String> {
  @override
  String build() => 'new_market';
  void setLocation(String id) => state = id;
}

final selectedLocationProvider =
    NotifierProvider<SelectedLocationNotifier, String>(
  SelectedLocationNotifier.new,
);

class MusicUiState {
  final bool isPlaying;
  final int trackIndex;
  const MusicUiState({this.isPlaying = false, this.trackIndex = 0});
}

class MusicUiNotifier extends Notifier<MusicUiState> {
  @override
  MusicUiState build() => const MusicUiState();

  Future<void> toggle() async {
    final audio = ref.read(audioServiceProvider);
    await audio.toggleMusic();
    state = MusicUiState(
      isPlaying: audio.isPlayingMusic,
      trackIndex: audio.currentTrackIndex,
    );
  }

  Future<void> playTrack(int index) async {
    final audio = ref.read(audioServiceProvider);
    await audio.playMusic(index);
    state = MusicUiState(
      isPlaying: audio.isPlayingMusic,
      trackIndex: audio.currentTrackIndex,
    );
  }

  Future<void> next() async {
    final audio = ref.read(audioServiceProvider);
    await audio.nextTrack();
    state = MusicUiState(
      isPlaying: audio.isPlayingMusic,
      trackIndex: audio.currentTrackIndex,
    );
  }

  Future<void> previous() async {
    final audio = ref.read(audioServiceProvider);
    await audio.previousTrack();
    state = MusicUiState(
      isPlaying: audio.isPlayingMusic,
      trackIndex: audio.currentTrackIndex,
    );
  }
}

final musicUiProvider = NotifierProvider<MusicUiNotifier, MusicUiState>(
  MusicUiNotifier.new,
);
