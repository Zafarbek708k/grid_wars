import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/entities/player_model.dart';
import '../../domain/services/platformer_wallet.dart';
import 'character_sprite.dart';
import 'pulse_art.dart';

class PlayerWidget extends StatelessWidget {
  const PlayerWidget({
    super.key,
    required this.player,
    required this.animationTime,
    this.hero = RunnerHero.pilot,
    this.armed = false,
    this.armored = false,
    this.cooldown = 0,
  });
  final RunnerHero hero;
  final bool armed, armored;
  final double cooldown;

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

    final crewFrame = switch (frame) {
      12 => 1,
      13 || 14 => 2,
      3 || 15 => 3,
      _ when running => 4 + (frame - 4) ~/ 2,
      _ => 0,
    };
    final pilot = hero == RunnerHero.pilot;
    final sprite = CharacterSprite(
      sheet: pilot ? CharacterSheet.hero : CharacterSheet.crew,
      size: Size(player.width, player.height),
      frame: pilot ? frame : crewFrame + (hero == RunnerHero.robot ? 8 : 0),
      facingLeft: player.direction == PlayerDirection.left,
      grounded: grounded,
      lift: lift,
      lean: idle ? math.sin(player.idleTime * 3.2) * .016 : 0,
      impactAge: grounded && player.landingAge < .28 ? player.landingAge : 1,
      powered: player.isBig,
      opacity: player.isInvulnerable && (animationTime * 14).floor().isEven ? .38 : 1,
    );
    if (!armed && !armored) return sprite;
    return CustomPaint(
      foregroundPainter: GearPainter(
        left: player.direction == PlayerDirection.left,
        recoil: ((cooldown - .19) / .13).clamp(0.0, 1.0),
        armored: armored,
        armed: armed,
        lift: lift,
      ),
      child: sprite,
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
