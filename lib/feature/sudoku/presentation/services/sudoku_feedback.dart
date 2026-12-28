import 'dart:async';

import 'package:flame_audio/flame_audio.dart';

/// Owns only short effects. Uses the app's existing, original sound assets.
class SudokuFeedback {
  final _players = <AudioPlayer>{};
  bool _enabled = true, _disposed = false;
  int _generation = 0;
  DateTime? _lastPlay;

  void setEnabled(bool value) {
    if (_enabled == value || _disposed) return;
    _enabled = value;
    if (!value) {
      _generation++;
      for (final player in _players.toList()) {
        unawaited(player.stop().catchError((Object _) {}));
      }
    }
  }

  void play({bool error = false, bool reward = false}) {
    if (_disposed || !_enabled || _players.length >= 3) return;
    final now = DateTime.now();
    if (_lastPlay != null && now.difference(_lastPlay!).inMilliseconds < 70) {
      return;
    }
    _lastPlay = now;
    unawaited(
      _play(
        reward
            ? 'reward'
            : error
            ? 'error'
            : 'pop',
        _generation,
      ),
    );
  }

  Future<void> _play(String file, int generation) async {
    final player = AudioPlayer();
    _players.add(player);
    try {
      await player.play(AssetSource('audio/farmstead/$file.wav'), volume: .24);
      if (_disposed || !_enabled || generation != _generation) {
        await player.stop();
      }
      await Future<void>.delayed(const Duration(milliseconds: 550));
    } catch (_) {
      // Missing audio support cannot interrupt a puzzle.
    } finally {
      if (_players.remove(player)) {
        try {
          await player.dispose();
        } catch (_) {}
      }
    }
  }

  void dispose() {
    _disposed = true;
    _generation++;
    for (final player in _players.toList()) {
      unawaited(player.dispose().catchError((Object _) {}));
    }
    _players.clear();
  }
}
