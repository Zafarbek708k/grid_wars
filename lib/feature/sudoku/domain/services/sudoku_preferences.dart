import 'package:grid_wars/core/service/storage_service.dart';

import '../entities/sudoku_difficulty.dart';

abstract final class SudokuPreferences {
  static const _soundKey = 'sudoku.sound';
  static const _difficultyKey = 'sudoku.difficulty';

  static bool get soundEnabled => StorageRepository.getBool(_soundKey, defValue: true);

  static SudokuDifficulty get difficulty {
    final saved = StorageRepository.getString(_difficultyKey);
    return SudokuDifficulty.values.where((value) => value.name == saved).firstOrNull ?? SudokuDifficulty.easy;
  }

  static Future<void> saveSound(bool value) async {
    try {
      await StorageRepository.putBool(key: _soundKey, value: value);
    } catch (_) {
      /* Keep playing if device storage is unavailable. */
    }
  }

  static Future<void> saveDifficulty(SudokuDifficulty value) async {
    try {
      await StorageRepository.putString(_difficultyKey, value.name);
    } catch (_) {
      /* The current session still keeps the preference. */
    }
  }
}
