import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/entities/turtle_model.dart';
import 'character_sprite.dart';

class TurtleWidget extends StatelessWidget {
  const TurtleWidget({super.key, required this.turtle});

  final TurtleModel turtle;

  @override
  Widget build(BuildContext context) {
    final t = turtle.defeatAge;
    final retreating = turtle.defeated;
    final bounce = ((t - .14) / .25).clamp(0.0, 1.0);
    return CharacterSprite(
      sheet: CharacterSheet.turtle,
      size: Size(turtle.width, turtle.height),
      frame: _frame(),
      facingLeft: turtle.direction < 0,
      impactAge: retreating ? t : 1,
      lift: retreating ? .1 * math.sin(bounce * math.pi) : 0,
      lean: retreating ? 0 : .023 * math.sin(turtle.stride * math.pi * 2),
      opacity: retreating ? ((TurtleModel.retreatDuration - t) / .21).clamp(0.0, 1.0) : 1,
    );
  }

  int _frame() {
    if (turtle.defeated) {
      // Surprise, tuck, pull the head in, then leave the shell briefly visible.
      if (turtle.defeatAge < .06) return 12;
      if (turtle.defeatAge < .13) return 13;
      if (turtle.defeatAge < .21) return 14;
      return 15;
    }
    if (turtle.turnAge < .05) return 2;
    if (turtle.turnAge < .12) return 1;
    if (turtle.turnAge < .16) return 0;
    if (turtle.turnAge < .21) return 3;
    return 4 + (turtle.stride * 8).floor() % 8;
  }
}
