import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Plays bespoke FINORA brand audio cues & tactile haptics via native Android SoundPool
/// (zero extra Dart audio dependencies, sub-5ms latency for 120Hz micro-interactions).
class FinoraSoundService {
  FinoraSoundService._();
  static final FinoraSoundService instance = FinoraSoundService._();

  static const MethodChannel _channel = MethodChannel('com.finora/sound');
  static const String _prefSoundEnabled = 'finora_sound_effects_enabled_v1';
  static const String _prefHapticEnabled = 'finora_haptic_feedback_enabled_v1';

  bool _soundEnabled = true;
  bool _hapticEnabled = true;
  bool _loaded = false;

  bool get soundEnabled => _soundEnabled;
  bool get hapticEnabled => _hapticEnabled;

  Future<void> init() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      _soundEnabled = prefs.getBool(_prefSoundEnabled) ?? true;
      _hapticEnabled = prefs.getBool(_prefHapticEnabled) ?? true;
      await _channel.invokeMethod('preload');
    } catch (_) {}
  }

  Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefSoundEnabled, enabled);
    } catch (_) {}
  }

  Future<void> setHapticEnabled(bool enabled) async {
    _hapticEnabled = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefHapticEnabled, enabled);
    } catch (_) {}
  }

  Future<void> playTxSaved({bool isPositive = false}) async {
    if (_hapticEnabled) {
      HapticFeedback.mediumImpact();
    }
    if (!_soundEnabled) return;
    await _playRaw(isPositive ? 'coin_refund' : 'tx_save');
  }

  Future<void> playBankChime({bool forcePreview = false}) async {
    if (_hapticEnabled) {
      HapticFeedback.lightImpact();
    }
    if (!forcePreview && !_soundEnabled) return;
    await _playRaw('bank_chime');
  }

  Future<void> playPreview(String soundKey) async {
    if (_hapticEnabled) {
      HapticFeedback.selectionClick();
    }
    await _playRaw(soundKey);
  }

  Future<void> _playRaw(String name) async {
    try {
      await _channel.invokeMethod('play', {'name': name, 'volume': 0.85});
    } catch (_) {}
  }
}
