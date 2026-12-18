import 'dart:convert';
import '../../../core/service/storage_service.dart';
import '../domain/farm_engine.dart';

/// All sessions share a write queue so reopening cannot race an exiting page.
class FarmSaveRepository {
  static const primary = 'farmstead.save.v1';
  static const backup = 'farmstead.save.backup.v1';
  bool futureVersion = false;
  static Future<void> _pendingWrites = Future.value();
  static int _pendingCount = 0;
  bool get hasPendingWrites => _pendingCount > 0;
  Future<void> waitForWrites() => _pendingWrites;

  Map<String, dynamic> _decode(String raw) {
    final j = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    if ((j['schemaVersion'] is int && (j['schemaVersion'] as int) > 1) ||
        (j['contentVersion'] is int && (j['contentVersion'] as int) > 1)) {
      futureVersion = true;
      throw const FormatException('Future save');
    }
    if (j['schemaVersion'] != 1) throw const FormatException('Invalid schema');
    final progress = Map<String, dynamic>.from(j['progress'] as Map);
    final settings = Map<String, dynamic>.from(j['settings'] as Map);
    if (progress['unlocked'] is! int ||
        (progress['unlocked'] as int) < 1 ||
        (progress['unlocked'] as int) > 12 ||
        progress['results'] is! Map ||
        progress['tutorials'] is! List ||
        (progress['tutorials'] as List).any((v) => v is! int || v < 1 || v > 12) ||
        settings['sound'] is! bool ||
        settings['vibration'] is! bool) {
      throw const FormatException('Invalid save');
    }
    for (final entry in (progress['results'] as Map).entries) {
      final id = int.parse(entry.key as String), result = Map<String, dynamic>.from(entry.value as Map);
      if (id < 1 ||
          id > 12 ||
          result['medal'] is! int ||
          result['best'] is! num ||
          (result['medal'] as int) < 1 ||
          (result['medal'] as int) > 3 ||
          !(result['best'] as num).isFinite ||
          (result['best'] as num) < 0) {
        throw const FormatException('Invalid progress');
      }
    }
    if (j['activeRun'] != null) {
      final run = restoreFarm(Map<String, dynamic>.from(j['activeRun'] as Map));
      if (run.status.name != 'paused') throw const FormatException('Invalid active run');
    }
    return j;
  }

  Map<String, dynamic>? load() {
    for (final key in [primary, backup]) {
      try {
        final raw = StorageRepository.getString(key);
        if (raw.isEmpty) continue;
        return _decode(raw);
      } catch (_) {
        if (futureVersion) return null;
      }
    }
    return null;
  }

  Future<void> save(Map<String, dynamic> data) {
    // Encode immediately, before the caller can mutate its live game state.
    final String encoded;
    try {
      encoded = jsonEncode(data);
    } catch (error, stack) {
      return Future.error(error, stack);
    }
    _pendingCount++;
    final write = _pendingWrites.then((_) => _write(encoded));
    // A failed write is reported to its caller without breaking later saves.
    _pendingWrites = write.then<void>(
      (_) {
        _pendingCount--;
      },
      onError: (Object error, StackTrace stack) {
        _pendingCount--;
      },
    );
    return write;
  }

  Future<void> _write(String encoded) async {
    if (futureVersion) throw StateError('Newer save version');
    _decode(encoded); // Validate new data before touching either saved copy.
    String raw = '';
    var validOld = false;
    try {
      raw = StorageRepository.getString(primary);
      if (raw.isNotEmpty) {
        _decode(raw);
        validOld = true;
      }
    } catch (_) {
      if (futureVersion) rethrow;
    }
    if (validOld && await StorageRepository.putString(backup, raw) != true) throw StateError('Backup failed');
    if (await StorageRepository.putString(primary, encoded) != true) throw StateError('Save failed');
  }
}
