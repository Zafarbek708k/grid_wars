import 'package:grid_wars/core/widgets/buttons/clay_button.dart';
import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/constants/game_accent_colors.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/feature/snake/domain/entities/direction.dart';
import 'package:grid_wars/feature/snake/game/snake_game.dart';
import 'package:grid_wars/feature/snake/presentation/blocs/snake_cubit/snake_cubit.dart';

class SnakePage extends StatefulWidget {
  const SnakePage({super.key});

  @override
  State<SnakePage> createState() => _SnakePageState();
}

class _SnakePageState extends State<SnakePage> {
  late final SnakeGame _game;
  double _accumDx = 0;
  double _accumDy = 0;

  static const double _swipeThreshold = 14;

  @override
  void initState() {
    super.initState();
    _game = SnakeGame(cubit: context.read<SnakeCubit>());
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    _accumDx += details.delta.dx;
    _accumDy += details.delta.dy;
    if (_accumDx.abs() < _swipeThreshold && _accumDy.abs() < _swipeThreshold) {
      return;
    }

    if (_accumDx.abs() > _accumDy.abs()) {
      _game.changeDirection(_accumDx > 0 ? Direction.right : Direction.left);
    } else {
      _game.changeDirection(_accumDy > 0 ? Direction.down : Direction.up);
    }
    _accumDx = 0;
    _accumDy = 0;
  }

  @override
  void dispose() {
    _game.slowSeconds.dispose();
    super.dispose();
  }

  void _playAgain() {
    context.read<SnakeCubit>().reset();
    _game.restart();
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = gameAccentColor(HomeScreenApps.snake);

    return GameScene(
      game: HomeScreenApps.snake,
      minBodyHeight: 500,
      actions: [
        GameTools(
          game: HomeScreenApps.snake,
          session: _game.cubit,
          onOpen: _game.cubit.pause,
          limit: () => _game.bonusLimit,
          grant: _game.grantBonus,
          small: 10,
          large: 30,
        ),
        BlocBuilder<SnakeCubit, SnakeState>(
          builder: (context, state) => Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ClayIconButton(
              icon: state.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              color: accent,
              onTap: state.isGameOver
                  ? () {}
                  : () {
                      final cubit = context.read<SnakeCubit>();
                      state.isPaused ? cubit.resume() : cubit.pause();
                    },
            ),
          ),
        ),
      ],
      body: BlocConsumer<SnakeCubit, SnakeState>(
        listenWhen: (previous, current) => !previous.isGameOver && current.isGameOver,
        listener: (context, state) {
          final cubit = context.read<SnakeCubit>();
          showDialog(
            context: context,
            useRootNavigator: false,
            barrierDismissible: false,
            builder: (_) => BlocProvider.value(
              value: cubit,
              child: _SnakeResultDialog(score: state.score, onPlayAgain: _playAgain),
            ),
          );
        },
        builder: (context, state) {
          return Column(
            children: [
              const SizedBox(height: 8),
              ValueListenableBuilder<int>(
                valueListenable: _game.slowSeconds,
                builder: (_, seconds, child) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    child!,
                    SizedBox(
                      height: 18,
                      child: seconds == 0
                          ? null
                          : Text(
                              '½× · $seconds s',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.lightBlueAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ],
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StatChip(label: 'SCORE', value: '${state.score}'),

                    _StatChip(label: 'BEST', value: '${state.best}'),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: GamePalette.forGame(HomeScreenApps.snake).tile(
                          color: const Color(0xFF0B1620),
                          border: Border.all(color: Colors.white24),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: GestureDetector(
                                onPanUpdate: _handlePanUpdate,
                                child: GameWidget(game: _game),
                              ),
                            ),
                            if (state.isPaused)
                              Positioned.fill(
                                child: Container(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  alignment: Alignment.center,
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'gameUi.paused'.tr(),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 22,
                                          letterSpacing: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('gameUi.snakeHint'.tr(), style: TextStyle(color: Colors.white38, fontSize: 12)),
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
      footer: GameAction(game: HomeScreenApps.snake, label: LocaleKeys.resetGame.tr(), onTap: _playAgain),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return GameStat(game: HomeScreenApps.snake, label: label, value: value);
  }
}

class _SnakeResultDialog extends StatelessWidget {
  final int score;
  final VoidCallback onPlayAgain;

  const _SnakeResultDialog({required this.score, required this.onPlayAgain});

  @override
  Widget build(BuildContext context) {
    return GameResultDialog(
      game: HomeScreenApps.snake,
      title: LocaleKeys.gameOver.tr(),
      details: [GameStat(game: HomeScreenApps.snake, label: LocaleKeys.score.tr(), value: '$score')],
      onReplay: () {
        Navigator.of(context).pop();
        onPlayAgain();
      },
    );
  }
}
