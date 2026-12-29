import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:grid_wars/feature/daily_challenge/domain/services/daily_challenge_service.dart';
import 'package:grid_wars/feature/game_stats/domain/services/game_stats_service.dart';
import 'package:grid_wars/feature/platformer/config/game_config.dart';
import 'package:grid_wars/feature/platformer/data/levels/levels.dart';
import 'package:grid_wars/feature/platformer/domain/entities/level_model.dart';
import 'package:grid_wars/feature/platformer/domain/entities/platform_model.dart';
import 'package:grid_wars/feature/platformer/domain/entities/player_model.dart';
import 'package:grid_wars/feature/platformer/domain/entities/power_up_model.dart';
import 'package:grid_wars/feature/platformer/domain/physics/collision_engine.dart';

import '../../domain/physics/blaster.dart';
import '../../domain/services/platformer_wallet.dart';

part 'game_interactions.dart';
part 'game_physics.dart';

enum GameStatus { ready, playing, paused, levelComplete, gameOver }

class GameController extends ChangeNotifier {
  final PlatformerWallet wallet;
  final blaster = Blaster();
  late bool armored;
  late LevelModel level;
  late PlayerModel player;

  int _currentLevelIndex = 0;
  bool get isLastLevel => _currentLevelIndex >= platformerLevelBuilders.length - 1;

  final List<PowerUpModel> activePowerUps = [];

  GameStatus _status = GameStatus.ready;
  GameStatus get status => _status;

  int _timeRemaining = GameConfig.defaultLevelTime;
  int get timeRemaining => _timeRemaining;

  int _coins = 0;
  int get coins => _coins;

  double _cameraX = 0.0;
  double get cameraX => _cameraX;

  double _viewportWidth = 800.0;
  double animationTime = 0.0;
  double _invulnerabilityLeft = 0.0;

  // Single ticker for controlled 60 FPS update
  Ticker? _ticker;
  Duration? _lastElapsed;
  double _secondAccumulator = 0.0;

  // Input states
  bool _isMovingLeft = false;
  bool _isMovingRight = false;

  double _axis = 0;
  bool _firing = false;
  GameController({TickerProvider? vsync, PlatformerWallet? wallet}) : wallet = wallet ?? PlatformerWallet() {
    armored = this.wallet.selected == RunnerHero.robot;
    level = platformerLevelBuilders[_currentLevelIndex]();
    player = PlayerModel(x: level.playerSpawn.dx, y: level.playerSpawn.dy);

    if (vsync != null) {
      attachTicker(vsync);
    }
  }

  void attachTicker(TickerProvider vsync) {
    _ticker?.dispose();
    _ticker = vsync.createTicker(_onTick);
  }

  void updateViewportWidth(double width) {
    if (width > 0 && _viewportWidth != width) {
      _viewportWidth = width;
      _updateCamera(0.0);
    }
  }

  void startGame() {
    _status = GameStatus.playing;
    _lastElapsed = null;
    _ticker?.start();
    notifyListeners();
  }

  void pauseGame() {
    if (_status == GameStatus.playing) {
      _status = GameStatus.paused;
      _releaseInput();
      _ticker?.stop();
      _lastElapsed = null;
      notifyListeners();
    }
  }

  int get lifeBonusLimit => _status == GameStatus.paused ? 9 - player.lives : 0;
  void addLives(int count) {
    if (count <= 0 || count > lifeBonusLimit) return;
    player.lives += count;
    notifyListeners();
  }

  void resumeGame() {
    if (_status == GameStatus.paused) {
      _status = GameStatus.playing;
      _lastElapsed = null;
      _ticker?.start();
      notifyListeners();
    }
  }

  void _loadLevel(int index) {
    final restarting = index == _currentLevelIndex;
    _currentLevelIndex = index;
    level = platformerLevelBuilders[index]();
    activePowerUps.clear();
    blaster.clear();
    armored = wallet.selected == RunnerHero.robot;
    if (restarting) player = PlayerModel(x: level.playerSpawn.dx, y: level.playerSpawn.dy);
    player.resetToSpawn(level.playerSpawn.dx, level.playerSpawn.dy);
    if (player.isBig) player.y -= GameConfig.playerBigHeight - GameConfig.playerSmallHeight;
    _timeRemaining = GameConfig.levelTimes[index];
    _coins = 0;
    _cameraX = 0.0;
    _releaseInput();
    _secondAccumulator = 0.0;
    animationTime = 0.0;
    _invulnerabilityLeft = 0.0;
    _status = GameStatus.playing;
    _lastElapsed = null;
    if (_ticker?.isActive == false) {
      _ticker?.start();
    }
    notifyListeners();
  }

  void restartLevel() => _loadLevel(_currentLevelIndex);

  void nextLevel() {
    if (isLastLevel) {
      restartLevel();
    } else {
      _loadLevel(_currentLevelIndex + 1);
    }
  }

  // --- Input Handlers (Hold-to-move & Keyboard) ---

  void steer(double x) {
    if (_status != GameStatus.playing) return;
    _axis = x.clamp(-1.0, 1.0);
    _updateHorizontalVelocity();
  }

  void fireDown() {
    if (_status != GameStatus.playing || wallet.ammo == 0) return;
    _firing = true;
    if (blaster.fire(player, wallet)) notifyListeners();
  }

  void fireUp() => _firing = false;

  void _releaseInput() {
    _isMovingLeft = _isMovingRight = _firing = false;
    _axis = 0;
    _updateHorizontalVelocity();
  }

  void onLeftDown() {
    if (_status != GameStatus.playing && _status != GameStatus.ready) return;
    _isMovingLeft = true;
    player.direction = PlayerDirection.left;
    _updateHorizontalVelocity();
  }

  void onLeftUp() {
    _isMovingLeft = false;
    _updateHorizontalVelocity();
  }

  void onRightDown() {
    if (_status != GameStatus.playing && _status != GameStatus.ready) return;
    _isMovingRight = true;
    player.direction = PlayerDirection.right;
    _updateHorizontalVelocity();
  }

  void onRightUp() {
    _isMovingRight = false;
    _updateHorizontalVelocity();
  }

  void jump() {
    if (_status != GameStatus.playing) return;

    // Strict No-Double-Jump rule: must be grounded
    if (!player.isGrounded) return;

    final double jumpForce = player.isBig ? GameConfig.jumpForceBig : GameConfig.jumpForce;
    player.velocityY = -jumpForce;
    player.isGrounded = false;
    player.isJumping = true;
    notifyListeners();
  }

  void _updateHorizontalVelocity() {
    final speed = (player.isBig ? GameConfig.playerSpeedBig : GameConfig.playerSpeed) * wallet.selected.speedFactor;
    final axis = _isMovingLeft == _isMovingRight ? _axis : (_isMovingLeft ? -1.0 : 1.0);
    player.velocityX = axis * speed;
    player.isMoving = axis != 0;
    if (axis != 0) player.direction = axis < 0 ? PlayerDirection.left : PlayerDirection.right;
  }

  // --- Main Controlled Game Loop (Physics & State Update) ---

  void _onTick(Duration elapsed) {
    if (_status != GameStatus.playing) return;

    if (_lastElapsed == null) {
      _lastElapsed = elapsed;
      return;
    }

    final int deltaMicros = (elapsed - _lastElapsed!).inMicroseconds;
    _lastElapsed = elapsed;

    // Clamp delta time to avoid large jumps if frame drops occur (max 33ms)
    final double dt = math.min(deltaMicros / 1000000.0, 0.033);
    if (dt <= 0) return;

    animationTime += dt;
    if (_invulnerabilityLeft > 0) {
      _invulnerabilityLeft = math.max(0, _invulnerabilityLeft - dt);
      player.isInvulnerable = _invulnerabilityLeft > 0;
    }
    final lives = player.lives;
    _updateTimer(dt);
    if (lives != player.lives) {
      notifyListeners();
      return;
    }
    final double previousPlayerBottom = player.bottom;
    for (final turtle in level.turtles) {
      turtle.update(dt);
    }
    player.score += blaster.advance(dt, level) * GameConfig.scoreEnemyDefeat;
    _updateHorizontalVelocity();
    if (_firing && wallet.ammo > 0) blaster.fire(player, wallet);
    final previousX = player.x;
    final wasGrounded = player.isGrounded;
    _updatePhysics(dt);
    if (lives == player.lives) _checkTurtleCollisions(previousPlayerBottom);
    if (lives != player.lives) {
      notifyListeners();
      return;
    }
    player.advanceMotion(dt, previousX: previousX, wasGrounded: wasGrounded);
    _checkCollectibles();
    _checkFinishCollision();
    _updateCamera(dt);

    notifyListeners();
  }

  void _updateTimer(double dt) {
    _secondAccumulator += dt;
    if (_secondAccumulator >= 1.0) {
      _secondAccumulator -= 1.0;
      _timeRemaining--;
      if (_timeRemaining <= 0) {
        _onTimeExpired();
      }
    }
  }

  void _updateCamera(double dt) {
    // Smooth camera following player at 35% of viewport width
    final double targetX = player.x - (_viewportWidth * 0.35);
    final double maxCameraX = math.max(0.0, level.worldWidth - _viewportWidth);

    _cameraX = targetX.clamp(0.0, maxCameraX);
  }

  void _handlePlayerDeath() {
    _releaseInput();
    blaster.clear();
    player.lives--;
    if (player.lives <= 0) {
      _status = GameStatus.gameOver;
      _ticker?.stop();
    } else {
      // Respawn player
      player.shrink();
      player.resetToSpawn(level.playerSpawn.dx, level.playerSpawn.dy);
      _invulnerabilityLeft = 1.3;
      player.isInvulnerable = true;
      _cameraX = 0.0;
    }
  }

  void _onTimeExpired() {
    _handlePlayerDeath();
    if (_status == GameStatus.playing) _timeRemaining = GameConfig.levelTimes[_currentLevelIndex];
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }
}
