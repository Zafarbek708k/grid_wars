import 'package:grid_wars/core/widgets/buttons/clay_button.dart';
import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/constants/app_colors.dart';
import 'package:grid_wars/core/constants/game_accent_colors.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/feature/tetris/game/tetris_game.dart';
import 'package:grid_wars/feature/tetris/presentation/blocs/tetris_cubit/tetris_cubit.dart';

class TetrisPage extends StatefulWidget {
  const TetrisPage({super.key});

  @override
  State<TetrisPage> createState() => _TetrisPageState();
}

class _TetrisPageState extends State<TetrisPage> {
  late final TetrisGame _game;

  @override
  void initState() {
    super.initState();
    _game = TetrisGame(cubit: context.read<TetrisCubit>());
  }

  @override
  void dispose() {
    _game.slowSeconds.dispose();
    super.dispose();
  }

  void _playAgain() {
    context.read<TetrisCubit>().reset();
    _game.restart();
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = gameAccentColor(HomeScreenApps.tetris);

    return GameScene(
      game: HomeScreenApps.tetris,
      minBodyHeight: 580,
      actions: [
        GameTools(
          game: HomeScreenApps.tetris,
          session: _game.cubit,
          onOpen: _game.cubit.pause,
          limit: () => _game.bonusLimit,
          grant: _game.grantBonus,
          small: 10,
          large: 30,
        ),
        BlocBuilder<TetrisCubit, TetrisState>(
          builder: (context, state) => Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ClayIconButton(
              icon: state.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              color: accent,
              onTap: state.isGameOver
                  ? () {}
                  : () {
                      final cubit = context.read<TetrisCubit>();
                      state.isPaused ? cubit.resume() : cubit.pause();
                    },
            ),
          ),
        ),
      ],
      body: BlocConsumer<TetrisCubit, TetrisState>(
        listenWhen: (previous, current) => !previous.isGameOver && current.isGameOver,
        listener: (context, state) {
          final cubit = context.read<TetrisCubit>();
          showDialog(
            context: context,
            useRootNavigator: false,
            barrierDismissible: false,
            builder: (_) => BlocProvider.value(
              value: cubit,
              child: _ResultDialog(score: state.score, onPlayAgain: _playAgain),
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

                    _StatChip(label: 'LEVEL', value: '${state.level}'),

                    _StatChip(label: 'LINES', value: '${state.lines}'),

                    _StatChip(label: 'NEXT', value: state.next),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: AspectRatio(
                      aspectRatio: 0.5,
                      child: Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: GamePalette.forGame(HomeScreenApps.tetris).tile(
                          color: const Color(0xFF0B1620),
                          border: Border.all(color: Colors.white24),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(child: GameWidget(game: _game)),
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
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ClayIconButton(icon: Icons.arrow_back_rounded, color: accent, size: 50, onTap: _game.moveLeft),
                    ClayIconButton(icon: Icons.rotate_right_rounded, color: accent, size: 50, onTap: _game.rotate),
                    ClayIconButton(icon: Icons.arrow_forward_rounded, color: accent, size: 50, onTap: _game.moveRight),
                    ClayIconButton(icon: Icons.arrow_downward_rounded, color: accent, size: 50, onTap: _game.softDrop),
                    ClayIconButton(
                      icon: Icons.keyboard_double_arrow_down_rounded,
                      color: AppColors.grey,
                      size: 50,
                      onTap: _game.hardDrop,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
      footer: GameAction(game: HomeScreenApps.tetris, label: LocaleKeys.resetGame.tr(), onTap: _playAgain),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return GameStat(game: HomeScreenApps.tetris, label: label, value: value);
  }
}

class _ResultDialog extends StatelessWidget {
  final int score;
  final VoidCallback onPlayAgain;

  const _ResultDialog({required this.score, required this.onPlayAgain});

  @override
  Widget build(BuildContext context) {
    return GameResultDialog(
      game: HomeScreenApps.tetris,
      title: LocaleKeys.gameOver.tr(),
      details: [GameStat(game: HomeScreenApps.tetris, label: LocaleKeys.score.tr(), value: '$score')],
      onReplay: () {
        Navigator.of(context).pop();
        onPlayAgain();
      },
    );
  }
}
