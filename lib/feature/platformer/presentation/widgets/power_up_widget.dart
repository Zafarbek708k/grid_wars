import 'package:flutter/material.dart';
import 'package:grid_wars/feature/platformer/config/game_config.dart';
import 'package:grid_wars/feature/platformer/domain/entities/power_up_model.dart';
import 'dart:math' as math;

class PowerUpWidget extends StatelessWidget {
  final PowerUpModel powerUp;
  final double animationTime;

  const PowerUpWidget({
    super.key,
    required this.powerUp,
    this.animationTime = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, math.sin(animationTime * 5 + powerUp.x) * 2),
      child: Container(
        width: powerUp.width,
        height: powerUp.height,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xffff5e58), Color(0xffb51835)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.0),
          boxShadow: [
            BoxShadow(
              color: GameConfig.mushroomColor.withValues(alpha: 0.6),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: const [
            Positioned(
              top: 4,
              child: Icon(Icons.circle, color: Colors.white, size: 8),
            ),
            Positioned(
              bottom: 3,
              child: Icon(Icons.circle, color: Color(0xfff5d6a2), size: 10),
            ),
          ],
        ),
      ),
    );
  }
}
