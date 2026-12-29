import 'dart:math' as math;
import 'dart:ui';

import '../entities/level_model.dart';
import '../entities/player_model.dart';
import '../entities/turtle_model.dart';
import '../services/platformer_wallet.dart';

class Pulse {
  Pulse(this.x, this.y, this.sign);
  double x;
  final double y;
  final double sign;
  double remaining = 470;
}

/// Sweeps each frame segment and stops at the first solid surface or shell.
class Blaster {
  final pulses = <Pulse>[];
  double cooldown = 0;

  bool fire(PlayerModel player, PlatformerWallet wallet) {
    if (cooldown > 0 || !wallet.useShot()) return false;
    final right = player.direction == PlayerDirection.right;
    pulses.add(Pulse(right ? player.right : player.left, player.bottom - player.height * .39, right ? 1 : -1));
    cooldown = .32;
    return true;
  }

  void clear() {
    pulses.clear();
    cooldown = 0;
  }

  int advance(double dt, LevelModel level) {
    cooldown = math.max(0, cooldown - dt);
    var hits = 0;
    pulses.removeWhere((pulse) {
      final distance = math.min(580 * dt, pulse.remaining);
      final end = pulse.x + pulse.sign * distance;
      final path = Rect.fromLTRB(math.min(pulse.x, end) - 3, pulse.y - 3, math.max(pulse.x, end) + 3, pulse.y + 3);
      double near(Rect r) => pulse.sign > 0 ? r.left - pulse.x : pulse.x - r.right;
      double first = double.infinity;
      TurtleModel? target;
      for (final platform in level.platforms) {
        if (platform.rect.overlaps(path)) first = math.min(first, near(platform.rect));
      }
      for (final turtle in level.turtles) {
        if (turtle.defeated || !turtle.rect.overlaps(path)) continue;
        if (near(turtle.rect) < first) {
          first = near(turtle.rect);
          target = turtle;
        }
      }
      if (target != null) {
        target.defeated = true;
        hits++;
      }
      pulse.x = end;
      pulse.remaining -= distance;
      return first.isFinite || pulse.remaining <= 0 || end < 0 || end > level.worldWidth;
    });
    return hits;
  }
}
