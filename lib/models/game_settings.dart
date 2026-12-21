import 'package:rickshaw_game/core/localization/app_strings.dart';
import 'package:rickshaw_game/models/weather_time.dart';

enum GraphicsQuality { low, medium, high }

class GameSettings {
  final AppLanguage language;
  final GraphicsQuality graphicsQuality;
  final double musicVolume;
  final double sfxVolume;
  final bool voiceNavigationEnabled;
  final bool realWorldGpsEnabled;
  final TimeOfDayMode timeOfDay;
  final WeatherMode weather;
  final double steeringSensitivity;

  const GameSettings({
    this.language = AppLanguage.en,
    this.graphicsQuality = GraphicsQuality.high,
    this.musicVolume = 0.7,
    this.sfxVolume = 0.85,
    this.voiceNavigationEnabled = true,
    this.realWorldGpsEnabled = false,
    this.timeOfDay = TimeOfDayMode.day,
    this.weather = WeatherMode.clear,
    this.steeringSensitivity = 1.0,
  });

  GameSettings copyWith({
    AppLanguage? language,
    GraphicsQuality? graphicsQuality,
    double? musicVolume,
    double? sfxVolume,
    bool? voiceNavigationEnabled,
    bool? realWorldGpsEnabled,
    TimeOfDayMode? timeOfDay,
    WeatherMode? weather,
    double? steeringSensitivity,
  }) {
    return GameSettings(
      language: language ?? this.language,
      graphicsQuality: graphicsQuality ?? this.graphicsQuality,
      musicVolume: musicVolume ?? this.musicVolume,
      sfxVolume: sfxVolume ?? this.sfxVolume,
      voiceNavigationEnabled:
          voiceNavigationEnabled ?? this.voiceNavigationEnabled,
      realWorldGpsEnabled: realWorldGpsEnabled ?? this.realWorldGpsEnabled,
      timeOfDay: timeOfDay ?? this.timeOfDay,
      weather: weather ?? this.weather,
      steeringSensitivity: steeringSensitivity ?? this.steeringSensitivity,
    );
  }

  Map<String, dynamic> toJson() => {
        'language': language.index,
        'graphicsQuality': graphicsQuality.index,
        'musicVolume': musicVolume,
        'sfxVolume': sfxVolume,
        'voiceNavigationEnabled': voiceNavigationEnabled,
        'realWorldGpsEnabled': realWorldGpsEnabled,
        'timeOfDay': timeOfDay.index,
        'weather': weather.index,
        'steeringSensitivity': steeringSensitivity,
      };

  factory GameSettings.fromJson(Map<String, dynamic> json) {
    return GameSettings(
      language: AppLanguage.values[json['language'] as int? ?? 0],
      graphicsQuality:
          GraphicsQuality.values[json['graphicsQuality'] as int? ?? 2],
      musicVolume: (json['musicVolume'] as num?)?.toDouble() ?? 0.7,
      sfxVolume: (json['sfxVolume'] as num?)?.toDouble() ?? 0.85,
      voiceNavigationEnabled:
          json['voiceNavigationEnabled'] as bool? ?? true,
      realWorldGpsEnabled: json['realWorldGpsEnabled'] as bool? ?? false,
      timeOfDay: TimeOfDayMode.values[json['timeOfDay'] as int? ?? 0],
      weather: WeatherMode.values[json['weather'] as int? ?? 0],
      steeringSensitivity:
          (json['steeringSensitivity'] as num?)?.toDouble() ?? 1.0,
    );
  }
}
