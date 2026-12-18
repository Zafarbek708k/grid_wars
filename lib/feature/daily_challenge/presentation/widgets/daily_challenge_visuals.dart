import 'package:easy_localization/easy_localization.dart';

import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/feature/daily_challenge/domain/entities/daily_challenge_game.dart';

extension DailyChallengeVisuals on DailyChallengeGame {
  HomeScreenApps get app => switch (id) {
    'farmstead' => HomeScreenApps.farmstead,
    'ticTacToe' => HomeScreenApps.ticTacToe,
    'math' => HomeScreenApps.math,
    'fifteenPuzzle' => HomeScreenApps.fifteenPuzzle,
    'sudoku' => HomeScreenApps.sudoku,
    'mario2D' => HomeScreenApps.mario2D,
    'game2048' => HomeScreenApps.game2048,
    'minesweeper' => HomeScreenApps.minesweeper,
    'wordSearch' => HomeScreenApps.wordSearch,
    'oceanSweep' => HomeScreenApps.oceanSweep,
    'snake' => HomeScreenApps.snake,
    'hangman' => HomeScreenApps.hangman,
    'tetris' => HomeScreenApps.tetris,
    'bubbleShooter' => HomeScreenApps.bubbleShooter,
    'chess' => HomeScreenApps.chess,
    _ => HomeScreenApps.ticTacToe,
  };

  String get localizedGoal => 'daily.goals.$id'.tr();
}
