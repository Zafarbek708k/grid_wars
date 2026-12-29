part of 'game_controller.dart';

extension _GameInteractions on GameController {
  void _collectCoin() {
    _coins++;
    player.score += GameConfig.scoreCoin;
    wallet.collect();
  }

  void _hitBlockFromBelow(PlatformModel platform) {
    if (platform.type != PlatformType.questionBlock || platform.isUsed) return;

    platform.isUsed = true;
    switch (platform.bonusType) {
      case BonusType.coin:
        _collectCoin();
        break;
      case BonusType.mushroom:
        activePowerUps.add(
          PowerUpModel(
            id: '${platform.id}_mushroom',
            x: platform.x + (platform.width - 30.0) / 2,
            y: platform.top - 30.0,
          ),
        );
        break;
      case null:
        break;
    }
  }

  void _checkCollectibles() {
    for (final coin in level.coins) {
      if (!coin.collected && CollisionEngine.isColliding(player.rect, coin.rect)) {
        coin.collected = true;
        _collectCoin();
      }
    }

    if (activePowerUps.isEmpty) return;
    activePowerUps.removeWhere((powerUp) {
      if (CollisionEngine.isColliding(player.rect, powerUp.rect)) {
        player.grow();
        player.score += GameConfig.scorePowerUp;
        return true;
      }
      return false;
    });
  }

  void _checkTurtleCollisions(double previousPlayerBottom) {
    for (final turtle in level.turtles) {
      if (turtle.defeated || !CollisionEngine.isColliding(player.rect, turtle.rect)) {
        continue;
      }

      final bool stomped = player.velocityY >= 0 && previousPlayerBottom <= turtle.rect.top + 8;
      if (stomped) {
        turtle.defeated = true;
        // Keep the feet on the shell for the first frame of the rebound.
        player.y = turtle.y - player.height;
        player.velocityY = -(player.isBig ? GameConfig.jumpForceBig : GameConfig.jumpForce) * 0.48;
        player.isGrounded = false;
        player.isJumping = true;
        player.score += GameConfig.scoreEnemyDefeat;
      } else if (!player.isInvulnerable) {
        if (armored || player.isBig) {
          if (armored) {
            armored = false;
          } else {
            player.shrink();
          }
          _invulnerabilityLeft = 1.2;
          player.isInvulnerable = true;
        } else {
          _handlePlayerDeath();
          return;
        }
      }
    }
  }

  void _checkFinishCollision() {
    if (CollisionEngine.isColliding(player.rect, level.finishPoint.rect)) {
      _releaseInput();
      _status = GameStatus.levelComplete;
      _ticker?.stop();
      // Add level clear score bonus
      player.score += 1000 + (_timeRemaining * GameConfig.scoreTimeBonusMultiplier);
      unawaited(DailyChallengeService.notifyGameCompleted('mario2D'));
      unawaited(GameStatsService.recordCompletion('mario2D', value: player.score));
    }
  }
}
