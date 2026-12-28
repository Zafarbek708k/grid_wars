import '../widgets/nard_dice_tray.dart';
import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/buttons/animated_button.dart';
import 'package:grid_wars/feature/nard/presentation/blocs/nard_bloc/nard_bloc.dart';

class Nard extends StatelessWidget {
  const Nard({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<NardBloc>();
    return GameScene(
      actions: [
        GameTools(
          game: HomeScreenApps.nard,
          session: session,
          limit: () => session.bonusLimit,
          grant: session.grantBonus,
          small: 2,
          large: 4,
          options: () => BlocBuilder<NardBloc, NardState>(
            bloc: session,
            builder: (_, state) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: GameMode.values.map((mode) {
                    final bool isSelected = state.mode == mode;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: AnimatedButton(
                        onTap: () => context.read<NardBloc>().add(SelectMode$NardEvent(mode: mode)),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: GamePalette.forGame(HomeScreenApps.nard).tile(
                            color: isSelected
                                ? GamePalette.forGame(HomeScreenApps.nard).accent.withValues(alpha: 0.2)
                                : Colors.white.withValues(alpha: 0.05),
                            border: Border.all(
                              color: isSelected ? GamePalette.forGame(HomeScreenApps.nard).accent : Colors.white24,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            mode == GameMode.friend ? 'xoUi.friend'.tr() : 'xoUi.bot'.tr(),
                            style: TextStyle(
                              color: isSelected ? GamePalette.forGame(HomeScreenApps.nard).accent : Colors.white70,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ],
      naturalBody: true,
      game: HomeScreenApps.nard,
      minBodyHeight: 410,
      body: BlocBuilder<NardBloc, NardState>(
        builder: (context, state) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _PlayerScoreCard(
                        label: 'PLAYER 1',
                        score: state.player1Score,
                        isActive: state.currentPlayer == 1,
                        color: GamePalette.forGame(HomeScreenApps.nard).accent,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _PlayerScoreCard(
                        label: state.mode == GameMode.bot ? 'BOT' : 'PLAYER 2',
                        score: state.player2Score,
                        isActive: state.currentPlayer == 2,
                        color: Colors.amberAccent,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              NardDiceTray(
                first: state.dice1,
                second: state.dice2,
                rollKey: '${state.player1Score}-${state.player2Score}',
              ),
              const SizedBox(height: 16),
              if (state.hasRolled)
                Text(
                  '+${state.lastRollTotal}',
                  style: const TextStyle(color: Colors.white70, fontSize: 20, fontWeight: FontWeight.w800),
                ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: GameAction(
                  game: HomeScreenApps.nard,
                  label: (state.isBotTurn ? 'gameUi.botRolling' : 'gameUi.rollDice').tr(),
                  icon: Icons.casino_rounded,
                  onTap: state.isBotTurn ? null : () => context.read<NardBloc>().add(const RollDice$NardEvent()),
                ),
              ),
            ],
          );
        },
      ),
      footer: GameAction(
        game: HomeScreenApps.nard,
        label: LocaleKeys.resetGame.tr(),
        onTap: () => context.read<NardBloc>().add(const ResetGame$NardEvent()),
      ),
    );
  }
}

class _PlayerScoreCard extends StatelessWidget {
  final String label;
  final int score;
  final bool isActive;
  final Color color;

  const _PlayerScoreCard({required this.label, required this.score, required this.isActive, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: GamePalette.forGame(HomeScreenApps.nard).tile(
        color: isActive ? color.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: isActive ? color : Colors.white24, width: isActive ? 2.5 : 1.0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(color: isActive ? color : Colors.white54, fontWeight: FontWeight.w800, letterSpacing: 1.2),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$score',
              style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}
