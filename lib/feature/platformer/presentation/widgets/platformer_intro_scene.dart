import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../domain/entities/coin_model.dart';
import '../../domain/entities/player_model.dart';
import '../../domain/entities/turtle_model.dart';
import '../../domain/services/platformer_wallet.dart';
import 'coin_widget.dart';
import 'player_widget.dart';
import 'platformer_intro_scenery.dart';
import 'turtle_widget.dart';

/// A decorative diorama. Its animation never starts the gameplay controller.
class PlatformerIntroScene extends StatefulWidget {
  const PlatformerIntroScene({super.key, this.hero = RunnerHero.pilot});
  final RunnerHero hero;

  @override
  State<PlatformerIntroScene> createState() => _PlatformerIntroSceneState();
}

class _PlatformerIntroSceneState extends State<PlatformerIntroScene> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(vsync: this, duration: const Duration(seconds: 8));
  final _hero = PlayerModel(x: 0, y: 0, width: 72, height: 104, isGrounded: true);
  final _turtle = TurtleModel(id: 'intro', x: 0, y: 0, width: 64, height: 58);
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

  // Sample the loop directly so a paused intro or a repeated build can't
  // advance the characters twice. The return trip stays on the island.
  void _poseCharacters(double time) {
    final approach = ((time - 1.8) / .32).clamp(0.0, 1.0);
    final jump = ((time - 2.12) / .88).clamp(0.0, 1.0);
    final back = ((time - 5.5) / .5).clamp(0.0, 1.0);
    final airborne = jump > 0 && jump < 1;
    final moving = (approach > 0 && approach < 1) || (back > 0 && back < 1);
    final center = 132 + 38 * approach + 39 * jump - 77 * back;
    _hero
      ..x = center - _hero.width / 2
      ..y = 238 - _hero.height - 216 * jump * (1 - jump)
      ..direction = time >= 5.3 && time < 6.6 ? PlayerDirection.left : PlayerDirection.right
      ..isMoving = moving
      ..isGrounded = !airborne
      ..velocityY = airborne ? (jump * 2 - 1) * 620 : 0
      ..stride = back > 0 ? back : approach * .5
      ..landingAge = time >= 3 ? time - 3 : 1
      ..idleTime = moving || airborne ? 0 : time % 3;

    final patrol = time % 4;
    final travel = (patrol - 2).abs() / 2;
    _turtle
      ..x = 240 + 60 * travel
      ..direction = patrol < 2 ? -1 : 1
      ..turnAge = time % 2
      ..stride = (time / 2) % 1;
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
                      _poseCharacters(time);
                      return Stack(
                        children: [
                          Positioned(left: 40, top: -8 + float, child: _island),
                          Positioned(
                            left: _hero.x,
                            top: _hero.y + float,
                            child: PlayerWidget(player: _hero, animationTime: time, hero: widget.hero),
                          ),
                          Positioned(
                            left: _turtle.x,
                            top: 231 - _turtle.height + float,
                            child: TurtleWidget(turtle: _turtle),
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
