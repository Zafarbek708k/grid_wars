import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/entities/player_model.dart';
import 'character_sprite.dart';

class PlayerWidget extends StatelessWidget {
  const PlayerWidget({super.key, required this.player, required this.animationTime});

  final PlayerModel player;
  final double animationTime;

  @override
  Widget build(BuildContext context) {
    final grounded = player.isGrounded;
    final running = grounded && player.isMoving && player.idleTime == 0;
    final frame = _frame(running);
    final idle = grounded && !running && player.landingAge > .15;
    // A little suspension at full extension, with feet planted on passing frames.
    final flight = math.cos(player.stride * math.pi * 4);
    final lift = switch (frame) {
      13 => .17,
      14 => .05,
      _ when running && player.landingAge >= .11 => .04 * math.max(0.0, flight),
      _ => 0.0,
    };

    return CharacterSprite(
      sheet: CharacterSheet.hero,
      size: Size(player.width, player.height),
      frame: frame,
      facingLeft: player.direction == PlayerDirection.left,
      grounded: grounded,
      lift: lift,
      lean: idle ? math.sin(player.idleTime * 3.2) * .016 : 0,
      impactAge: grounded && player.landingAge < .28 ? player.landingAge : 1,
      powered: player.isBig,
      opacity: player.isInvulnerable && (animationTime * 14).floor().isEven ? .38 : 1,
    );
  }

  int _frame(bool running) {
    if (!player.isGrounded) {
      if (player.velocityY < -115) return 12;
      if (player.velocityY > 115) return 14;
      return 13;
    }
    if (player.landingAge < .055) return 15;
    if (player.landingAge < .11) return 3;
    if (running) return 4 + (player.stride * 8).floor() % 8;

    final time = player.idleTime % 5.2;
    if ((time > 1.65 && time < 1.76) || (time > 4.78 && time < 4.89)) return 2;
    if (time > 2.55 && time < 3.65) return 1;
    return 0;
  }
}
