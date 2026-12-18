import 'dart:async';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/services.dart';

/// Owns its players so leaving the farm cannot leave music behind.
class FarmFeedback {
  AudioPlayer? _music;
  final List<AudioPlayer> _effects = [];
  bool _wanted = false, _disposed = false;
  Future<void> _queue = Future.value();
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);
  void music(bool enabled) {
    if (_wanted == enabled || _disposed) return;
    _wanted = enabled;
    _queue = _queue.then((_) async {
      if (_disposed) return;
      try {
        if (!_wanted) {
          await _music?.pause();
          return;
        }
        if (_music == null) {
          _music = AudioPlayer();
          await _music!.setReleaseMode(ReleaseMode.loop);
          await _music!.play(AssetSource('audio/farmstead/meadow.wav'), volume: 0.16);
        } else {
          await _music!.resume();
        }
      } catch (_) {
        /* Sound is optional; never stop gameplay. */
      }
    });
  }

  void effect(String key, {required bool sound, required bool vibration}) {
    if (_disposed || DateTime.now().difference(_last).inMilliseconds < 90) return;
    _last = DateTime.now();
    if (vibration) {
      unawaited(
        (key == 'bear' || key == 'failed' ? HapticFeedback.heavyImpact() : HapticFeedback.selectionClick()).catchError(
          (_) {},
        ),
      );
    }
    if (!sound) return;
    final file = switch (key) {
      'bear' || 'failed' || 'flee' => 'alert',
      'sale' || 'success' => 'reward',
      'error' => 'error',
      _ => 'pop',
    };
    unawaited(_play(file));
  }

  Future<void> _play(String file) async {
    if (_effects.length >= 3 || _disposed) return;
    final p = AudioPlayer();
    _effects.add(p);
    try {
      await p.play(AssetSource('audio/farmstead/$file.wav'), volume: 0.28);
    } catch (_) {}
    // Short effects last at most 450 ms. Disposal cancels every owned player.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (_effects.remove(p)) await p.dispose();
  }

  Future<void> dispose() async {
    _disposed = true;
    _wanted = false;
    await _queue;
    await _music?.dispose();
    final players = _effects.toList();
    _effects.clear();
    for (final p in players) {
      await p.dispose();
    }
  }
}
