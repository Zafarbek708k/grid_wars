import 'package:flutter/material.dart';
import 'package:grid_wars/feature/platformer/config/game_config.dart';
import 'package:grid_wars/feature/platformer/domain/entities/coin_model.dart';
import 'dart:math' as math;

class CoinWidget extends StatelessWidget {
  final CoinModel coin;
  final double animationTime;

  const CoinWidget({super.key, required this.coin, this.animationTime = 0});

  @override
  Widget build(BuildContext context) {
    final double bob = math.sin(animationTime * 4 + coin.x * .01) * 3;
    return Transform.translate(
      offset: Offset(0, bob),
      child: Transform.scale(
        scaleX: .78 + math.sin(animationTime * 6 + coin.x).abs() * .22,
        child: Container(
          width: coin.width,
          height: coin.height,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xfffff08a), Color(0xffffb300)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFB8860B), width: 2.0),
            boxShadow: [
              BoxShadow(
                color: GameConfig.coinColor.withValues(alpha: 0.6),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: const Center(
            child: Text(
              '¢',
              style: TextStyle(
                color: Color(0xFFB8860B),
                fontWeight: FontWeight.w900,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
