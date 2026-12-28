import 'package:flutter_test/flutter_test.dart';
import 'package:grid_wars/feature/sudoku/presentation/blocs/sudoku_bloc/sudoku_bloc.dart';

int correctCells(SudokuState state) => [
  for (var r = 0; r < 9; r++)
    for (var c = 0; c < 9; c++)
      if (state.board[r][c] == state.solution[r][c]) 1,
].length;

void main() {
  test('an earned hint fills one cell correctly without adding mistakes', () async {
    final bloc = SudokuBloc();
    await bloc.stream.firstWhere((state) => state.board.isNotEmpty);
    final before = bloc.state;
    final revision = bloc.roundRevision;
    final next = bloc.stream.first;
    bloc.add(RewardedHint$SudokuEvent(revision: revision));
    final after = await next;
    expect(correctCells(after), correctCells(before) + 1);
    expect(after.mistakes, before.mistakes);
    expect(after.givens, before.givens);
    await bloc.close();
  });

  test('a hint earned for an old puzzle cannot change a reset puzzle', () async {
    final bloc = SudokuBloc();
    await bloc.stream.firstWhere((state) => state.board.isNotEmpty);
    final oldRevision = bloc.roundRevision;
    final selected = bloc.stream.first;
    final cell = [
      for (var r = 0; r < 9; r++)
        for (var c = 0; c < 9; c++)
          if (bloc.state.givens[r][c] == 0) (r, c),
    ].first;
    bloc.add(SelectCell$SudokuEvent(row: cell.$1, col: cell.$2));
    await selected;
    final reset = bloc.stream.first;
    bloc.add(const ResetGame$SudokuEvent());
    await reset;
    final before = bloc.state;
    bloc.add(RewardedHint$SudokuEvent(revision: oldRevision));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, before);
    expect(bloc.canReceiveAdHint(oldRevision), isFalse);
    await bloc.close();
  });
}
