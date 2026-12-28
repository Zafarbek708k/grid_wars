import 'package:grid_wars/core/service/half_speed.dart';
import 'dart:ui' show Color;
import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;

import 'package:grid_wars/feature/tetris/domain/services/tetris_engine.dart';
import 'package:grid_wars/feature/tetris/game/components/tetris_board.dart';
import 'package:grid_wars/feature/tetris/game/tetris_config.dart';
import 'package:grid_wars/feature/tetris/presentation/blocs/tetris_cubit/tetris_cubit.dart';

/// The Flame layer: pure rendering/ticking, no BuildContext. Collision,
/// rotation and line-clear rules live in [TetrisEngine]; scoring/game-over
/// UI state lives in [cubit]. This class only advances the engine (via
/// gravity or player input) and relays the outcome.
class TetrisGame extends FlameGame {
  TetrisGame({required this.cubit});

  @override
  Color backgroundColor() => const Color(0xFF1C2440);

  final TetrisCubit cubit;
  final TetrisConfig config = const TetrisConfig();

  late final TetrisEngine engine;
  late final TetrisBoard board;

  final slowSeconds = HalfSpeed();
  int get bonusLimit => isLoaded && cubit.state.isPaused && !cubit.state.isGameOver && slowSeconds.value == 0 ? 30 : 0;
  void grantBonus(int seconds) {
    if (seconds <= 0 || seconds > bonusLimit) return;
    slowSeconds.start(seconds);
  }

  double _stepTimer = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    engine = TetrisEngine();
    final double cellSize = math.min(size.x / engine.columns, size.y / engine.rows);
    final double boardWidth = cellSize * engine.columns;
    final double boardHeight = cellSize * engine.rows;
    board = TetrisBoard(engine: engine, cellSize: cellSize)
      ..position = Vector2((size.x - boardWidth) / 2, (size.y - boardHeight) / 2);
    await add(board);
    _fitBoard();
    _syncCubit();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) _fitBoard();
  }

  void _fitBoard() {
    if (size.x <= 0 || size.y <= 0 || board.cellSize <= 0) return;
    final width = engine.columns * board.cellSize;
    final height = engine.rows * board.cellSize;
    final scale = math.min(size.x / width, size.y / height);
    board.scale.setAll(scale);
    board.position.setValues((size.x - width * scale) / 2, (size.y - height * scale) / 2);
  }

  void moveLeft() => _act(() => engine.moveLeft());

  void moveRight() => _act(() => engine.moveRight());

  void rotate() => _act(() => engine.rotate());

  void softDrop() => _act(() => engine.step());

  void hardDrop() => _act(() => engine.hardDrop());

  void restart() {
    slowSeconds.start(0);
    if (!isLoaded || cubit.isClosed) return;
    engine.reset();
    _stepTimer = 0;
    _syncCubit();
  }

  void _act(void Function() action) {
    if (!isLoaded || cubit.isClosed || cubit.state.isGameOver || cubit.state.isPaused) return;
    action();
    _syncCubit();
  }

  void _syncCubit() {
    if (cubit.isClosed) return;
    if (engine.isGameOver) {
      cubit.gameOver(score: engine.score);
    } else {
      cubit.sync(
        score: engine.score,
        level: engine.level,
        lines: engine.linesCleared,
        next: engine.nextType.name.toUpperCase(),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isLoaded || cubit.isClosed || cubit.state.isGameOver || cubit.state.isPaused) return;

    _stepTimer += slowSeconds.advance(dt);
    final double interval = config.dropInterval(engine.level);
    if (_stepTimer < interval) return;
    _stepTimer = 0;

    engine.step();
    _syncCubit();
  }

  @override
  void lifecycleStateChange(AppLifecycleState state) {
    super.lifecycleStateChange(state);
    if (state != AppLifecycleState.resumed) {
      cubit.pause();
    }
  }
}
