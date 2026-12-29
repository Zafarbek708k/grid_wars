part of 'game_controller.dart';

extension _GamePhysics on GameController {
  void _updatePhysics(double dt) {
    // Only ground-connected stairs and pipes have solid sides. Floating
    // platforms still allow a jump past the edge and a landing from above.
    final before = player.rect;
    player.x += player.velocityX * dt;
    for (final block in level.platforms) {
      if (block.type != PlatformType.brick && block.type != PlatformType.pipe) continue;
      if (before.bottom <= block.top || before.top >= block.bottom) continue;
      if (before.right <= block.left && player.right > block.left) {
        player.x = block.left - player.width;
      } else if (before.left >= block.right && player.left < block.right) {
        player.x = block.right;
      } else {
        continue;
      }
      player.velocityX = 0;
      player.isMoving = false;
    }

    // World boundary clamping
    if (player.x < 0) {
      player.x = 0;
    } else if (player.x + player.width > level.worldWidth) {
      player.x = level.worldWidth - player.width;
    }

    // 2. Vertical integration with gravity
    player.velocityY += GameConfig.gravity * dt;
    if (player.velocityY > GameConfig.maxFallSpeed) {
      player.velocityY = GameConfig.maxFallSpeed;
    }

    final double previousTop = player.top;
    final double previousBottom = player.bottom;
    player.y += player.velocityY * dt;

    // 3. Landing resolution: standing on top of a platform
    bool landedOnAnyPlatform = false;

    for (final platform in level.platforms) {
      if (CollisionEngine.isLandingOnTop(
        player: player.rect,
        platform: platform.rect,
        previousBottom: previousBottom,
        velocityY: player.velocityY,
      )) {
        player.y = platform.top - player.height;
        player.velocityY = 0.0;
        player.isGrounded = true;
        player.isJumping = false;
        landedOnAnyPlatform = true;
        break;
      }
    }

    if (!landedOnAnyPlatform) {
      player.isGrounded = false;
      if (player.velocityY > 10.0) {
        player.isJumping = true;
      }
    }

    // 4. Ceiling resolution: jumping into the underside of a platform stops
    //    the ascent (the hero's head bumps the block) instead of tunnelling
    //    through it, and pops a question block's bonus if it has one.
    for (final platform in level.platforms) {
      if (CollisionEngine.isHittingFromBelow(
        player: player.rect,
        block: platform.rect,
        previousTop: previousTop,
        velocityY: player.velocityY,
      )) {
        player.y = platform.bottom;
        player.velocityY = 0.0;
        player.isJumping = false;
        _hitBlockFromBelow(platform);
        break;
      }
    }

    // 5. Pit hazard check (falling off the bottom of the world)
    if (player.y > level.worldHeight + 80) {
      _handlePlayerDeath();
    }
  }
}
