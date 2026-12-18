import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:grid_wars/feature/platformer/config/game_config.dart';

class GameBackground extends StatelessWidget {
  final double cameraX;
  final double worldHeight;
  final double animationTime;

  const GameBackground({
    super.key,
    required this.cameraX,
    required this.worldHeight,
    this.animationTime = 0,
  });

  @override
  Widget build(BuildContext context) {
    // Parallax factor: background elements scroll slower than foreground
    final double parallaxOffset = cameraX * 0.25;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3A7BD5), Color(0xFF5C94FC), Color(0xFF90C2FF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          // Distant mountains (Parallax)
          Positioned(
            bottom: GameConfig.groundHeight + 10,
            left: -parallaxOffset % 600 - 100,
            child: Row(
              children: List.generate(
                8,
                (i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 140),
                  child: Icon(
                    Icons.landscape_rounded,
                    size: 90,
                    color: const Color(0xFF2C7436).withValues(alpha: 0.35),
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            top: 22 + math.sin(animationTime * .9) * 2,
            right: 26,
            child: Transform.rotate(
              angle: animationTime * .12,
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [Color(0xfffff6a6), Color(0xffffb52d)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xffffd65b).withValues(alpha: .65),
                      blurRadius: 22,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.wb_sunny_rounded,
                    color: Color(0xfffff3a1),
                    size: 36,
                  ),
                ),
              ),
            ),
          ),

          // Floating clouds (gentle drift and bob)
          Positioned(
            top: 25 + math.sin(animationTime * 1.1) * 3,
            left: -(cameraX * 0.1) % 500,
            child: Row(
              children: List.generate(
                6,
                (i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 100),
                  child: Transform.translate(
                    offset: Offset(math.sin(animationTime * .8 + i) * 3, 0),
                    child: Icon(
                      Icons.cloud_rounded,
                      size: i % 2 == 0 ? 56 : 42,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FinishFlagWidget extends StatelessWidget {
  final double width;
  final double height;

  const FinishFlagWidget({super.key, this.width = 44.0, this.height = 160.0});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Flag Pole
          Container(
            width: 8,
            height: height,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.black54, width: 1.5),
            ),
          ),

          // Pole Top Ball
          Positioned(
            top: 0,
            child: Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                color: Colors.amber,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.amberAccent,
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),

          // Flag Banner
          Positioned(
            top: 14,
            left: 20,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black38,
                    blurRadius: 6,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.sports_score,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
