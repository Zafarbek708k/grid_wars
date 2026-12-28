import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grid_wars/core/service/storage_service.dart';
import 'package:grid_wars/feature/sudoku/domain/entities/sudoku_bonus.dart';
import 'package:grid_wars/feature/sudoku/domain/entities/sudoku_difficulty.dart';
import 'package:grid_wars/feature/sudoku/domain/services/sudoku_preferences.dart';
import 'package:grid_wars/feature/sudoku/presentation/blocs/sudoku_bloc/sudoku_bloc.dart';

void main() {
  late SudokuBloc bloc;

  Future<SudokuState> send(SudokuEvent event) {
    final next = bloc.stream.first;
    bloc.add(event);
    return next;
  }

  (int, int) editableCell() => [
    for (var row = 0; row < 9; row++)
      for (var col = 0; col < 9; col++)
        if (!bloc.state.isGiven(row, col)) (row, col),
  ].first;

  Future<(int, int)> enterWrongNumber() async {
    final (row, col) = editableCell();
    await send(SelectCell$SudokuEvent(row: row, col: col));
    await send(InputNumber$SudokuEvent(value: bloc.state.solution[row][col] % 9 + 1));
    return (row, col);
  }

  RewardedBonus$SudokuEvent reward(SudokuBonus bonus, {Object? token, int? revision}) =>
      RewardedBonus$SudokuEvent(revision: revision ?? bloc.roundRevision, bonus: bonus, claimToken: token ?? Object());

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageRepository.getInstance();
  });

  setUp(() async {
    await SudokuPreferences.saveSound(true);
    await SudokuPreferences.saveDifficulty(SudokuDifficulty.easy);
    bloc = SudokuBloc();
    await bloc.stream.firstWhere((state) => state.board.isNotEmpty);
  });

  tearDown(() async {
    if (!bloc.isClosed) await bloc.close();
  });

  test('three-cell reward fills exactly three cells for one claim', () async {
    final before = bloc.state;
    final (r, c) = editableCell();
    await send(SelectCell$SudokuEvent(row: r, col: c));
    final after = await send(reward(SudokuBonus.revealThree));
    expect(after.rewardsReceived, 1);
    expect(after.board[r][c], after.solution[r][c]);
    expect([
      for (var row = 0; row < 9; row++)
        for (var col = 0; col < 9; col++)
          if (before.board[row][col] != after.board[row][col]) after.board[row][col],
    ], hasLength(3));
  });

  test('a hint fills exactly one cell and keeps givens and mistakes', () async {
    final before = bloc.state;
    final after = await send(reward(SudokuBonus.revealCell));
    var changed = 0;
    for (var row = 0; row < 9; row++) {
      for (var col = 0; col < 9; col++) {
        if (before.board[row][col] != after.board[row][col]) {
          changed++;
          expect(after.board[row][col], after.solution[row][col]);
        }
      }
    }
    expect(changed, 1);
    expect(after.givens, before.givens);
    expect(after.mistakes, before.mistakes);
    expect(after.rewardsReceived, 1);
  });

  test('the same earned claim cannot grant a second bonus', () async {
    final token = Object();
    await send(reward(SudokuBonus.revealCell, token: token));
    final before = bloc.state;
    bloc.add(reward(SudokuBonus.revealCell, token: token));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, before);
  });

  test('clearing wrong numbers preserves correct inputs and historical mistakes', () async {
    final (row, col) = await enterWrongNumber();
    final correct = [
      for (var r = 0; r < 9; r++)
        for (var c = 0; c < 9; c++)
          if (!bloc.state.isGiven(r, c) && (r != row || c != col)) (r, c),
    ].first;
    await send(SelectCell$SudokuEvent(row: correct.$1, col: correct.$2));
    await send(InputNumber$SudokuEvent(value: bloc.state.solution[correct.$1][correct.$2]));
    final before = bloc.state;
    final after = await send(reward(SudokuBonus.clearWrongNumbers));
    expect(after.board[row][col], 0);
    expect(after.board[correct.$1][correct.$2], before.board[correct.$1][correct.$2]);
    expect(after.givens, before.givens);
    expect(after.wrongNumbers, 0);
    expect(after.mistakes, before.mistakes);
  });

  test('mistake forgiveness changes only the counter, not the board', () async {
    await enterWrongNumber();
    final before = bloc.state;
    final after = await send(reward(SudokuBonus.resetMistakes));
    expect(after.mistakes, 0);
    expect(after.board, before.board);
    expect(after.rewardsReceived, before.rewardsReceived + 1);
  });

  test('bonuses with nothing to fix are unavailable and do not change state', () async {
    expect(bloc.canReceiveAdBonus(bloc.roundRevision, SudokuBonus.clearWrongNumbers), isFalse);
    expect(bloc.canReceiveAdBonus(bloc.roundRevision, SudokuBonus.resetMistakes), isFalse);
    final before = bloc.state;
    bloc.add(reward(SudokuBonus.resetMistakes));
    bloc.add(reward(SudokuBonus.clearWrongNumbers));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, before);
  });

  test('a reward from before restart cannot modify the restarted puzzle', () async {
    await enterWrongNumber();
    final previousRound = bloc.roundRevision;
    await send(const ResetGame$SudokuEvent());
    final before = bloc.state;
    bloc.add(reward(SudokuBonus.revealCell, revision: previousRound));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, before);
  });

  test('a reward from before a difficulty change cannot modify the new puzzle', () async {
    final previousRound = bloc.roundRevision;
    await send(const NewGame$SudokuEvent(difficulty: SudokuDifficulty.hard));
    final before = bloc.state;
    bloc.add(reward(SudokuBonus.revealCell, revision: previousRound));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, before);
  });

  test('sound and difficulty settings survive a fresh bloc', () async {
    await send(const SetSound$SudokuEvent(false));
    await send(const NewGame$SudokuEvent(difficulty: SudokuDifficulty.medium));
    expect(bloc.state.soundEnabled, isFalse);
    expect(SudokuPreferences.soundEnabled, isFalse);
    expect(SudokuPreferences.difficulty, SudokuDifficulty.medium);
    await bloc.close();
    bloc = SudokuBloc();
    await bloc.stream.firstWhere((state) => state.board.isNotEmpty);
    expect(bloc.state.soundEnabled, isFalse);
    expect(bloc.state.difficulty, SudokuDifficulty.medium);
  });

  test('repeating an incorrect digit does not count the same input twice', () async {
    final (row, col) = await enterWrongNumber();
    final before = bloc.state;
    bloc.add(InputNumber$SudokuEvent(value: before.board[row][col]));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, before);
  });
}
