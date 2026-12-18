import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../domain/entities/coin_model.dart';
import '../../domain/entities/player_model.dart';
import '../../domain/entities/turtle_model.dart';
import 'coin_widget.dart';
import 'player_widget.dart';
import 'platformer_intro_scenery.dart';
import 'turtle_widget.dart';

/// A decorative diorama. Its animation never starts the gameplay controller.
class PlatformerIntroScene extends StatefulWidget {
  const PlatformerIntroScene({super.key});

  @override
  State<PlatformerIntroScene> createState() => _PlatformerIntroSceneState();
}

class _PlatformerIntroSceneState extends State<PlatformerIntroScene> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(vsync: this, duration: const Duration(seconds: 8));
  final _hero = PlayerModel(x: 0, y: 0, width: 60, height: 84, isMoving: true, isGrounded: true);
  final _turtle = TurtleModel(id: 'intro', x: 0, y: 0);
  final _coins = List.generate(3, (i) => CoinModel(id: 'intro-$i', x: i * 24, y: 0, width: 21, height: 21));
  late final Widget _island = Image.asset(
    'assets/images/game_cards/mario2D.webp',
    width: 360,
    height: 360,
    fit: BoxFit.contain,
    cacheWidth: 720,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion.stop();
      _motion.value = .12;
    } else if (!_motion.isAnimating) {
      _motion.repeat();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 440,
              height: 360,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: RepaintBoundary(child: CustomPaint(painter: PlatformerIntroScenery())),
                  ),
                  AnimatedBuilder(
                    animation: _motion,
                    builder: (context, _) {
                      final time = _motion.value * 8;
                      final float = math.sin(time * math.pi / 4) * 4;
                      // A complete hop fits inside the loop, with both feet landing
                      // at the same position before the next walking cycle.
                      final hop = ((_motion.value - .38) / .24).clamp(0.0, 1.0);
                      final jump = math.sin(hop * math.pi) * 45;
                      _hero.isGrounded = jump < 1;
                      _hero.isJumping = jump >= 1;
                      _turtle.direction = math.cos(time * math.pi / 4) < 0 ? -1 : 1;
                      return Stack(
                        children: [
                          Positioned(left: 40, top: -8 + float, child: _island),
                          Positioned(
                            left: 155,
                            top: 151 + float - jump,
                            child: PlayerWidget(player: _hero, animationTime: time),
                          ),
                          Positioned(
                            left: 254 + math.sin(time * math.pi / 4) * 13,
                            top: 211 + float,
                            child: TurtleWidget(turtle: _turtle, animationTime: time),
                          ),
                          for (var i = 0; i < _coins.length; i++)
                            Positioned(
                              left: 80 + i * 29,
                              top: 94 - i * 14 + float,
                              child: CoinWidget(coin: _coins[i], animationTime: time),
                            ),
                          for (var i = 0; i < 9; i++)
                            Positioned(
                              left: 65 + ((i * 47) % 320).toDouble(),
                              top: 42 + ((i * 37) % 235) + math.sin(time * 1.4 + i) * 6,
                              child: Opacity(
                                opacity: .25 + (math.sin(time * 2 + i) + 1) * .3,
                                child: Container(
                                  width: i.isEven ? 3 : 5,
                                  height: i.isEven ? 3 : 5,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFFE9A0),
                                    shape: BoxShape.circle,
                                    boxShadow: [BoxShadow(color: Color(0xFFFFD15F), blurRadius: 8)],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
