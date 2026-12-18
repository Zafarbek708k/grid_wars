import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/buttons/animated_button.dart';
import 'package:grid_wars/feature/sudoku/domain/entities/sudoku_difficulty.dart';
import 'package:grid_wars/feature/sudoku/presentation/blocs/sudoku_bloc/sudoku_bloc.dart';

class Sudoku extends StatelessWidget {
  const Sudoku({super.key});

  @override
  Widget build(BuildContext context) {
    return GameScene(
      game: HomeScreenApps.sudoku,
      minBodyHeight: 610,
      body: BlocConsumer<SudokuBloc, SudokuState>(
        listenWhen: (p, c) => !p.isSolved && c.isSolved,
        listener: (context, state) {
          if (state.isSolved) {
            final bloc = context.read<SudokuBloc>();
            showDialog(
              context: context,
              useRootNavigator: false,
              barrierDismissible: false,
              builder: (_) => BlocProvider.value(
                value: bloc,
                child: _WinDialog(mistakes: state.mistakes),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.board.isEmpty) return const SizedBox.shrink();

          return Column(
            children: [
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: SudokuDifficulty.values.map((difficulty) {
                  final bool isSelected = state.difficulty == difficulty;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: AnimatedButton(
                      onTap: () => context.read<SudokuBloc>().add(NewGame$SudokuEvent(difficulty: difficulty)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: GamePalette.forGame(HomeScreenApps.sudoku).tile(
                          color: isSelected
                              ? GamePalette.forGame(HomeScreenApps.sudoku).accent.withValues(alpha: 0.2)
                              : Colors.white.withValues(alpha: 0.05),
                          border: Border.all(
                            color: isSelected ? GamePalette.forGame(HomeScreenApps.sudoku).accent : Colors.white24,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'gameUi.${difficulty.name}'.tr(),
                          style: TextStyle(
                            color: isSelected ? GamePalette.forGame(HomeScreenApps.sudoku).accent : Colors.white70,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Text(
                '${'gameUi.mistakes'.tr()}: ${state.mistakes}',
                style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700, letterSpacing: 1.0),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AspectRatio(aspectRatio: 1, child: _SudokuGrid(state: state)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _NumberPad(state: state),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
      footer: GameAction(
        game: HomeScreenApps.sudoku,
        label: LocaleKeys.resetGame.tr(),
        onTap: () => context.read<SudokuBloc>().add(const ResetGame$SudokuEvent()),
      ),
    );
  }
}

class _SudokuGrid extends StatelessWidget {
  final SudokuState state;

  const _SudokuGrid({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: GamePalette.forGame(HomeScreenApps.sudoku).tile(border: Border.all(color: Colors.white70, width: 2)),
      child: GridView.builder(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 81,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 9),
        itemBuilder: (context, index) {
          final int row = index ~/ 9;
          final int col = index % 9;
          final int value = state.board[row][col];
          final bool isGiven = state.isGiven(row, col);
          final bool isSelected = state.selectedRow == row && state.selectedCol == col;
          final bool isPeer =
              state.selectedRow == row ||
              state.selectedCol == col ||
              (state.selectedRow != null &&
                  state.selectedCol != null &&
                  state.selectedRow! ~/ 3 == row ~/ 3 &&
                  state.selectedCol! ~/ 3 == col ~/ 3);
          final bool hasError = value != 0 && !isGiven && state.hasError(row, col);

          return GestureDetector(
            onTap: () => context.read<SudokuBloc>().add(SelectCell$SudokuEvent(row: row, col: col)),
            child: Container(
              decoration: GamePalette.forGame(HomeScreenApps.sudoku).tile(
                color: isSelected
                    ? const Color(0xFFD9BCEB)
                    : isPeer
                    ? const Color(0xFFE9D5EC)
                    : const Color(0xFFFFEBD0),
                border: Border(
                  right: BorderSide(
                    color: Color(0xFF745181).withValues(alpha: (col + 1) % 3 == 0 ? 0.7 : 0.15),
                    width: (col + 1) % 3 == 0 ? 1.5 : 0.5,
                  ),
                  bottom: BorderSide(
                    color: Color(0xFF745181).withValues(alpha: (row + 1) % 3 == 0 ? 0.7 : 0.15),
                    width: (row + 1) % 3 == 0 ? 1.5 : 0.5,
                  ),
                ),
              ),
              alignment: Alignment.center,
              child: value == 0
                  ? null
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Text(
                          '$value',
                          style: TextStyle(
                            color: hasError
                                ? Colors.redAccent
                                : (isGiven ? const Color(0xFF45334F) : const Color(0xFF7951B2)),
                            fontWeight: isGiven ? FontWeight.w700 : FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}

class _NumberPad extends StatelessWidget {
  final SudokuState state;

  const _NumberPad({required this.state});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, constraints) => Wrap(
          spacing: 6,
          runSpacing: 8,
          children: [
            for (var number = 1; number <= 10; number++)
              SizedBox(
                width: (constraints.maxWidth - 24) / 5,
                height: 44,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: state.isSolved
                        ? null
                        : () {
                            final bloc = context.read<SudokuBloc>();
                            number == 10
                                ? bloc.add(const Erase$SudokuEvent())
                                : bloc.add(InputNumber$SudokuEvent(value: number));
                          },
                    child: Container(
                      decoration: GamePalette.forGame(HomeScreenApps.sudoku).surface(light: true, radius: 10),
                      alignment: Alignment.center,
                      child: number == 10
                          ? const Icon(Icons.backspace_outlined, color: Color(0xFF7951B2), size: 20)
                          : FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '$number',
                                style: const TextStyle(
                                  color: Color(0xFF45334F),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WinDialog extends StatelessWidget {
  final int mistakes;

  const _WinDialog({required this.mistakes});

  @override
  Widget build(BuildContext context) {
    return GameResultDialog(
      game: HomeScreenApps.sudoku,
      title: LocaleKeys.youWin.tr(),
      details: [GameStat(game: HomeScreenApps.sudoku, label: 'gameUi.mistakes'.tr(), value: '$mistakes')],
      onReplay: () {
        final difficulty = context.read<SudokuBloc>().state.difficulty;
        Navigator.of(context).pop();
        context.read<SudokuBloc>().add(NewGame$SudokuEvent(difficulty: difficulty));
      },
    );
  }
}
