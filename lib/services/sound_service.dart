import 'dart:io' show Platform;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Plays lightweight, low-latency in-game WAV sound effects.
/// Safely no-ops on web, desktop tests, or environments without audio bindings.
class SoundService {
  static bool enabled = true;

  static AudioPlayer? _tapPlayer;
  static AudioPlayer? _fxPlayer;
  static DateTime _lastTapAt = DateTime.fromMillisecondsSinceEpoch(0);

  static bool get _isSupportedPlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static AudioPlayer? _getTapPlayer() {
    if (!_isSupportedPlatform) return null;
    try {
      return _tapPlayer ??= (AudioPlayer()
        ..setReleaseMode(ReleaseMode.stop)
        ..setPlayerMode(PlayerMode.lowLatency));
    } catch (_) {
      return null;
    }
  }

  static AudioPlayer? _getFxPlayer() {
    if (!_isSupportedPlatform) return null;
    try {
      return _fxPlayer ??= (AudioPlayer()
        ..setReleaseMode(ReleaseMode.stop)
        ..setPlayerMode(PlayerMode.lowLatency));
    } catch (_) {
      return null;
    }
  }

  static Future<void> _play(
    String fileName, {
    double volume = 0.75,
    bool isTap = false,
  }) async {
    if (!enabled || !_isSupportedPlatform) return;
    try {
      final player = isTap ? _getTapPlayer() : _getFxPlayer();
      if (player == null) return;
      await player.stop();
      await player.play(
        AssetSource('audio/$fileName'),
        volume: volume,
      );
    } catch (_) {
      // Safe no-op in tests or unsupported devices
    }
  }

  /// Soft coin/click sound for Tap & Earn terminal (rate-limited to avoid clipping).
  static Future<void> playTap() async {
    final now = DateTime.now();
    if (now.difference(_lastTapAt).inMilliseconds < 55) return;
    _lastTapAt = now;
    await _play('sfx_tap.wav', volume: 0.45, isTap: true);
  }

  /// Classic "ka-ching!" cash register sound for sales, profits, dividends & rewards.
  static Future<void> playCashSell() =>
      _play('sfx_cash_register.wav', volume: 0.85);

  /// Clean ascending chime for purchases, hires & upgrades.
  static Future<void> playBuy() => _play('sfx_buy.wav', volume: 0.65);

  /// Celebration fanfare chord for level-up, IPO, achievement or jackpot.
  static Future<void> playLevelUp() => _play('sfx_level_up.wav', volume: 0.85);

  /// Mechanical ticks for Risk Room slot spins.
  static Future<void> playSlotSpin() =>
      _play('sfx_slot_spin.wav', volume: 0.60);

  /// Subtle low buzz when an action fails or is locked.
  static Future<void> playError() => _play('sfx_error.wav', volume: 0.55);

  static Future<void> dispose() async {
    try {
      await _tapPlayer?.dispose();
      await _fxPlayer?.dispose();
    } catch (_) {}
    _tapPlayer = null;
    _fxPlayer = null;
  }
}
