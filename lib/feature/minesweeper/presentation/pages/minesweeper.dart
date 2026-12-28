import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/buttons/animated_button.dart';
import 'package:grid_wars/feature/minesweeper/presentation/blocs/minesweeper_bloc/minesweeper_bloc.dart';

class Minesweeper extends StatelessWidget {
  const Minesweeper({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<MinesweeperBloc>();
    return GameScene(
      actions: [
        GameTools(
          game: HomeScreenApps.minesweeper,
          session: session,
          limit: () => session.bonusLimit,
          grant: session.grantBonus,
          options: () => BlocBuilder<MinesweeperBloc, MinesweeperState>(
            bloc: session,
            builder: (_, state) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: MinesweeperDifficulty.values.map((difficulty) {
                    final bool isSelected = state.difficulty == difficulty;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: AnimatedButton(
                        onTap: () => context.read<MinesweeperBloc>().add(
                          SelectDifficulty$MinesweeperEvent(difficulty: difficulty),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: GamePalette.forGame(HomeScreenApps.minesweeper).tile(
                            color: isSelected
                                ? GamePalette.forGame(HomeScreenApps.minesweeper).accent.withValues(alpha: 0.2)
                                : Colors.white.withValues(alpha: 0.05),
                            border: Border.all(
                              color: isSelected
                                  ? GamePalette.forGame(HomeScreenApps.minesweeper).accent
                                  : Colors.white24,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'gameUi.${difficulty.name}'.tr(),
                            style: TextStyle(
                              color: isSelected
                                  ? GamePalette.forGame(HomeScreenApps.minesweeper).accent
                                  : Colors.white70,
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
      game: HomeScreenApps.minesweeper,
      minBodyHeight: 390,
      body: BlocConsumer<MinesweeperBloc, MinesweeperState>(
        listenWhen: (p, c) => (!p.isWin && c.isWin) || (!p.isGameOver && c.isGameOver),
        listener: (context, state) {
          if (state.isWin) {
            final bloc = context.read<MinesweeperBloc>();
            showDialog(
              context: context,
              useRootNavigator: false,
              barrierDismissible: false,
              builder: (_) => BlocProvider.value(value: bloc, child: const _ResultDialog(isWin: true)),
            );
          } else if (state.isGameOver) {
            final bloc = context.read<MinesweeperBloc>();
            showDialog(
              context: context,
              useRootNavigator: false,
              barrierDismissible: false,
              builder: (_) => BlocProvider.value(value: bloc, child: const _ResultDialog(isWin: false)),
            );
          }
        },
        builder: (context, state) {
          if (state.board.isEmpty) return const SizedBox.shrink();

          return Column(
            children: [
              const SizedBox(height: 8),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.flag, color: Colors.redAccent, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    '${state.difficulty.mineCount - state.flaggedCount}',
                    style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: GridView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.difficulty.rows * state.difficulty.cols,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: state.difficulty.cols,
                          crossAxisSpacing: 1,
                          mainAxisSpacing: 1,
                        ),
                        itemBuilder: (context, index) {
                          final int row = index ~/ state.difficulty.cols;
                          final int col = index % state.difficulty.cols;
                          return _CellWidget(
                            cell: state.board[row][col],
                            onTap: () =>
                                context.read<MinesweeperBloc>().add(RevealCell$MinesweeperEvent(row: row, col: col)),
                            onLongPress: () =>
                                context.read<MinesweeperBloc>().add(ToggleFlag$MinesweeperEvent(row: row, col: col)),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('gameUi.mineHint'.tr(), style: TextStyle(color: Colors.white38, fontSize: 12)),
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
      footer: GameAction(
        game: HomeScreenApps.minesweeper,
        label: LocaleKeys.resetGame.tr(),
        onTap: () => context.read<MinesweeperBloc>().add(const ResetGame$MinesweeperEvent()),
      ),
    );
  }
}

class _CellWidget extends StatelessWidget {
  final MineCell cell;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _CellWidget({required this.cell, required this.onTap, required this.onLongPress});

  static const List<Color> _numberColors = [
    Colors.transparent,
    Color(0xFF25579C),
    Color(0xFF38652A),
    Color(0xFFB03832),
    Color(0xFF70419B),
    Color(0xFF93471F),
    Color(0xFF237C82),
    Color(0xFF252F2D),
    Color(0xFF6A7166),
  ];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        decoration: GamePalette.forGame(HomeScreenApps.minesweeper).tile(
          color: cell.isRevealed ? const Color(0xFFE8E5BF) : const Color(0xFF8EB44B),
          borderRadius: BorderRadius.circular(3),
        ),
        alignment: Alignment.center,
        child: cell.isFlagged
            ? const Icon(Icons.flag, color: Colors.redAccent, size: 14)
            : !cell.isRevealed
            ? null
            : cell.isMine
            ? const Icon(Icons.brightness_1, color: Colors.black87, size: 12)
            : cell.adjacentMines == 0
            ? null
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Text(
                    '${cell.adjacentMines}',
                    style: TextStyle(
                      color: _numberColors[cell.adjacentMines.clamp(0, 8)],
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _ResultDialog extends StatelessWidget {
  final bool isWin;

  const _ResultDialog({required this.isWin});

  @override
  Widget build(BuildContext context) {
    return GameResultDialog(
      game: HomeScreenApps.minesweeper,
      title: (isWin ? LocaleKeys.youWin : LocaleKeys.gameOver).tr(),
      details: [],
      onReplay: () {
        Navigator.of(context).pop();
        context.read<MinesweeperBloc>().add(const ResetGame$MinesweeperEvent());
      },
    );
  }
}
