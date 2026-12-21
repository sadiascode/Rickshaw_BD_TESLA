import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceNavService {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  bool _ttsAvailable = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final isBdAvailable = await _tts.isLanguageAvailable('bn-BD');
      if (isBdAvailable == true) {
        await _tts.setLanguage('bn-BD');
        _ttsAvailable = true;
      } else {
        final isBnIn = await _tts.isLanguageAvailable('bn-IN');
        if (isBnIn == true) {
          await _tts.setLanguage('bn-IN');
          _ttsAvailable = true;
        }
      }
      await _tts.setSpeechRate(0.46);
      await _tts.setPitch(1.0);
    } catch (e) {
      debugPrint('TTS init skipped: $e');
      _ttsAvailable = false;
    }
  }

  Future<void> speakBangla(String text, {required bool enabled}) async {
    if (!enabled) return;
    await init();
    if (!_ttsAvailable) return;
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (e) {
      debugPrint('TTS speak error: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
