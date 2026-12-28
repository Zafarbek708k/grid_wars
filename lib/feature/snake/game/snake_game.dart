import 'package:grid_wars/core/service/half_speed.dart';
import 'dart:ui' show Color;
import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;

import 'package:grid_wars/feature/snake/domain/entities/direction.dart';
import 'package:grid_wars/feature/snake/domain/services/snake_engine.dart';
import 'package:grid_wars/feature/snake/game/components/snake_board.dart';
import 'package:grid_wars/feature/snake/game/snake_config.dart';
import 'package:grid_wars/feature/snake/presentation/blocs/snake_cubit/snake_cubit.dart';

/// The Flame layer: pure rendering/ticking, no BuildContext. Collision and
/// growth rules live in [SnakeEngine]; scoring/game-over UI state lives in
/// [cubit]. This class only advances the engine on a fixed-step timer and
/// relays the outcome.
class SnakeGame extends FlameGame {
  SnakeGame({required this.cubit});

  @override
  Color backgroundColor() => const Color(0xFF352346);

  final SnakeCubit cubit;
  final SnakeConfig config = const SnakeConfig();

  late final SnakeEngine engine;
  late final SnakeBoard board;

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
    final int columns = math.max(10, (size.x / config.cellSize).floor());
    final int rows = math.max(10, (size.y / config.cellSize).floor());
    engine = SnakeEngine(columns: columns, rows: rows);
    await add(board = SnakeBoard(engine: engine, cellSize: config.cellSize));
    _fitBoard();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) _fitBoard();
  }

  void _fitBoard() {
    if (size.x <= 0 || size.y <= 0) return;
    final width = engine.columns * board.cellSize;
    final height = engine.rows * board.cellSize;
    final scale = math.min(size.x / width, size.y / height);
    board.scale.setAll(scale);
    board.position.setValues((size.x - width * scale) / 2, (size.y - height * scale) / 2);
  }

  void changeDirection(Direction direction) {
    if (!isLoaded || cubit.isClosed) return;
    engine.setDirection(direction);
  }

  void restart() {
    slowSeconds.start(0);
    if (!isLoaded || cubit.isClosed) return;
    engine.reset();
    _stepTimer = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isLoaded || cubit.isClosed || cubit.state.isGameOver || cubit.state.isPaused) return;

    _stepTimer += slowSeconds.advance(dt);
    final double interval = config.stepInterval(cubit.state.score);
    if (_stepTimer < interval) return;
    _stepTimer = 0;

    final bool ate = engine.step();
    if (engine.isGameOver) {
      cubit.gameOver();
    } else if (ate) {
      cubit.eat();
    }
  }

  @override
  void lifecycleStateChange(AppLifecycleState state) {
    super.lifecycleStateChange(state);
    if (state != AppLifecycleState.resumed) {
      cubit.pause();
    }
  }
}
