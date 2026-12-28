import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/game_scene/game_palette.dart';
import '../blocs/sudoku_bloc/sudoku_bloc.dart';

class SudokuGrid extends StatelessWidget {
  final SudokuState state;

  const SudokuGrid({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final palette = GamePalette.forGame(HomeScreenApps.sudoku);
    return Container(
      decoration: palette.tile(border: Border.all(color: Colors.white70, width: 2)),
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

          return Semantics(
            button: !isGiven && !state.isSolved,
            selected: isSelected,
            label: 'sudokuUi.cell'.tr(
              namedArgs: {'row': '${row + 1}', 'col': '${col + 1}', 'value': value == 0 ? 'sudokuUi.empty'.tr() : '$value'},
            ),
            child: GestureDetector(
              onTap: isGiven || state.isSolved ? null : () => context.read<SudokuBloc>().add(SelectCell$SudokuEvent(row: row, col: col)),
              child: Container(
                decoration: palette.tile(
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
                              color: hasError ? Colors.redAccent : (isGiven ? const Color(0xFF45334F) : const Color(0xFF7951B2)),
                              fontWeight: isGiven ? FontWeight.w700 : FontWeight.w800,
                              fontSize: 16,
                            ),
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
