import 'package:grid_wars/core/widgets/buttons/clay_button.dart';
import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/constants/game_accent_colors.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/feature/bubble_shooter/game/bubble_shooter_game.dart';
import 'package:grid_wars/feature/bubble_shooter/presentation/blocs/bubble_shooter_cubit/bubble_shooter_cubit.dart';

const Map<String, Color> _swatchColors = {
  'red': Color(0xFFEF5350),
  'blue': Color(0xFF42A5F5),
  'green': Color(0xFF66BB6A),
  'yellow': Color(0xFFFDD835),
  'purple': Color(0xFFAB47BC),
};

class BubbleShooterPage extends StatefulWidget {
  const BubbleShooterPage({super.key});

  @override
  State<BubbleShooterPage> createState() => _BubbleShooterPageState();
}

class _BubbleShooterPageState extends State<BubbleShooterPage> {
  late final BubbleShooterGame _game;

  @override
  void initState() {
    super.initState();
    _game = BubbleShooterGame(cubit: context.read<BubbleShooterCubit>());
  }

  void _playAgain() {
    context.read<BubbleShooterCubit>().reset();
    _game.restart();
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = gameAccentColor(HomeScreenApps.bubbleShooter);

    return GameScene(
      game: HomeScreenApps.bubbleShooter,
      minBodyHeight: 600,
      actions: [
        GameTools(
          game: HomeScreenApps.bubbleShooter,
          session: _game.cubit,
          onOpen: _game.cubit.pause,
          limit: () => _game.bonusLimit,
          grant: _game.grantBonus,
          small: 2,
          large: 6,
        ),
        BlocBuilder<BubbleShooterCubit, BubbleShooterState>(
          builder: (context, state) => Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ClayIconButton(
              icon: state.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              color: accent,
              onTap: state.isGameOver
                  ? () {}
                  : () {
                      final cubit = context.read<BubbleShooterCubit>();
                      state.isPaused ? cubit.resume() : cubit.pause();
                    },
            ),
          ),
        ),
      ],
      body: BlocConsumer<BubbleShooterCubit, BubbleShooterState>(
        listenWhen: (previous, current) => !previous.isGameOver && current.isGameOver,
        listener: (context, state) {
          final cubit = context.read<BubbleShooterCubit>();
          showDialog(
            context: context,
            useRootNavigator: false,
            barrierDismissible: false,
            builder: (_) => BlocProvider.value(
              value: cubit,
              child: _ResultDialog(won: state.isWin, score: state.score, onPlayAgain: _playAgain),
            ),
          );
        },
        builder: (context, state) {
          return Column(
            children: [
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _StatChip(label: 'SCORE', value: '${state.score}'),

                  _StatChip(label: 'BEST', value: '${state.best}'),

                  _SwatchChip(label: 'NEXT', colorName: state.next),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AspectRatio(
                      aspectRatio: 0.58,
                      child: Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: GamePalette.forGame(HomeScreenApps.bubbleShooter).tile(
                          color: const Color(0xFF0B1620),
                          border: Border.all(color: Colors.white24),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: GestureDetector(
                                onPanStart: (d) => _game.updateAim(Vector2(d.localPosition.dx, d.localPosition.dy)),
                                onPanUpdate: (d) => _game.updateAim(Vector2(d.localPosition.dx, d.localPosition.dy)),
                                onPanEnd: (_) => _game.fire(),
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
                child: Text('gameUi.bubbleHint'.tr(), style: TextStyle(color: Colors.white38, fontSize: 12)),
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
      footer: GameAction(game: HomeScreenApps.bubbleShooter, label: LocaleKeys.resetGame.tr(), onTap: _playAgain),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return GameStat(game: HomeScreenApps.bubbleShooter, label: label, value: value);
  }
}

class _SwatchChip extends StatelessWidget {
  final String label;
  final String colorName;

  const _SwatchChip({required this.label, required this.colorName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: GamePalette.forGame(HomeScreenApps.bubbleShooter).tile(
        color: Colors.white.withValues(alpha: 0.06),
        border: Border.all(color: Colors.white24),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.8),
          ),
          const SizedBox(height: 2),
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(shape: BoxShape.circle, color: _swatchColors[colorName] ?? Colors.white24),
          ),
        ],
      ),
    );
  }
}

class _ResultDialog extends StatelessWidget {
  final bool won;
  final int score;
  final VoidCallback onPlayAgain;

  const _ResultDialog({required this.won, required this.score, required this.onPlayAgain});

  @override
  Widget build(BuildContext context) {
    return GameResultDialog(
      game: HomeScreenApps.bubbleShooter,
      title: (won ? LocaleKeys.youWin : LocaleKeys.gameOver).tr(),
      details: [GameStat(game: HomeScreenApps.bubbleShooter, label: LocaleKeys.score.tr(), value: '$score')],
      onReplay: () {
        Navigator.of(context).pop();
        onPlayAgain();
      },
    );
  }
}
