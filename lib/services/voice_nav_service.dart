import 'dart:async';
import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum VoiceSpeaker { driver, passenger }

class _VoiceQueueItem {
  final String text;
  final VoiceSpeaker speaker;
  final double pitch;
  final VoidCallback? onStart;
  final VoidCallback? onComplete;

  _VoiceQueueItem({
    required this.text,
    required this.speaker,
    required this.pitch,
    this.onStart,
    this.onComplete,
  });
}

class VoiceNavService {
  final FlutterTts _tts = FlutterTts();
  final Queue<_VoiceQueueItem> _queue = Queue();
  bool _initialized = false;
  bool _ttsAvailable = false;
  bool _isSpeaking = false;
  bool _muted = false;
  Completer<void>? _currentCompleter;

  bool get isMuted => _muted;

  void setMuted(bool muted) {
    _muted = muted;
    if (muted) {
      skipAll();
    }
  }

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
      await _tts.setSpeechRate(0.47);
      _tts.setCompletionHandler(() {
        _currentCompleter?.complete();
        _currentCompleter = null;
      });
      _tts.setCancelHandler(() {
        _currentCompleter?.complete();
        _currentCompleter = null;
      });
      _tts.setErrorHandler((_) {
        _currentCompleter?.complete();
        _currentCompleter = null;
      });
    } catch (e) {
      debugPrint('TTS init skipped: $e');
      _ttsAvailable = false;
    }
  }

  Future<void> enqueue({
    required String text,
    required VoiceSpeaker speaker,
    required bool enabled,
    double? pitchOverride,
    VoidCallback? onStart,
    VoidCallback? onComplete,
  }) async {
    if (!enabled || _muted) {
      onStart?.call();
      onComplete?.call();
      return;
    }
    final pitch = pitchOverride ?? (speaker == VoiceSpeaker.driver ? 0.86 : 1.14);
    _queue.add(
      _VoiceQueueItem(
        text: text,
        speaker: speaker,
        pitch: pitch,
        onStart: onStart,
        onComplete: onComplete,
      ),
    );
    if (!_isSpeaking) {
      await _processQueue();
    }
  }

  Future<void> _processQueue() async {
    if (_isSpeaking) return;
    _isSpeaking = true;
    await init();

    while (_queue.isNotEmpty) {
      final item = _queue.removeFirst();
      item.onStart?.call();
      if (_ttsAvailable && !_muted) {
        try {
          _currentCompleter = Completer<void>();
          await _tts.setPitch(item.pitch);
          await _tts.setSpeechRate(
            item.speaker == VoiceSpeaker.driver ? 0.46 : 0.49,
          );
          await _tts.speak(item.text);
          // Safety timeout so queue never deadlocks if engine doesn't fire completion
          await _currentCompleter!.future.timeout(
            const Duration(seconds: 6),
            onTimeout: () {},
          );
        } catch (e) {
          debugPrint('TTS speak error: $e');
        }
      } else {
        // Offline / emulator fallback: readable subtitle pacing
        await Future.delayed(const Duration(milliseconds: 1600));
      }
      item.onComplete?.call();
    }

    _isSpeaking = false;
  }

  Future<void> speakBangla(String text, {required bool enabled}) => enqueue(
        text: text,
        speaker: VoiceSpeaker.passenger,
        enabled: enabled,
      );

  Future<void> skipCurrent() async {
    try {
      await _tts.stop();
    } catch (_) {}
    _currentCompleter?.complete();
    _currentCompleter = null;
  }

  Future<void> skipAll() async {
    _queue.clear();
    await skipCurrent();
  }

  Future<void> stop() => skipAll();
}
