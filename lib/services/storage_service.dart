import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rickshaw_game/models/game_settings.dart';
import 'package:rickshaw_game/models/player_profile.dart';
import 'package:rickshaw_game/models/rickshaw_config.dart';

class StorageService {
  static const _profileKey = 'rickshaw_player_profile_v1';
  static const _rickshawKey = 'rickshaw_config_v1';
  static const _settingsKey = 'rickshaw_settings_v1';

  Future<PlayerProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null) {
      return PlayerProfile(dailyMissions: DailyMission.defaults());
    }
    try {
      return PlayerProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return PlayerProfile(dailyMissions: DailyMission.defaults());
    }
  }

  Future<void> saveProfile(PlayerProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<RickshawConfig> loadRickshawConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_rickshawKey);
    if (raw == null) return const RickshawConfig();
    try {
      return RickshawConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const RickshawConfig();
    }
  }

  Future<void> saveRickshawConfig(RickshawConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_rickshawKey, jsonEncode(config.toJson()));
  }

  Future<GameSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null) return const GameSettings();
    try {
      return GameSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const GameSettings();
    }
  }

  Future<void> saveSettings(GameSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }
}
