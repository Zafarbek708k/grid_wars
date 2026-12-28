import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:grid_wars/core/service/half_speed.dart';
import 'package:grid_wars/core/service/storage_service.dart';
import 'package:grid_wars/feature/bubble_shooter/domain/services/bubble_shooter_engine.dart';
import 'package:grid_wars/feature/chess/presentation/blocs/chess_bloc/chess_bloc.dart';
import 'package:grid_wars/feature/game_2048/presentation/blocs/game2048_bloc/game2048_bloc.dart';
import 'package:grid_wars/feature/hangman/presentation/blocs/hangman_bloc/hangman_bloc.dart';
import 'package:grid_wars/feature/mental/presentation/blocs/mental_bloc/mental_bloc.dart';
import 'package:grid_wars/feature/minesweeper/presentation/blocs/minesweeper_bloc/minesweeper_bloc.dart';
import 'package:grid_wars/feature/nard/presentation/blocs/nard_bloc/nard_bloc.dart';
import 'package:grid_wars/feature/puzzle15/presentation/blocs/puzzle15_bloc/puzzle15_bloc.dart';
import 'package:grid_wars/feature/word_search/presentation/blocs/word_search_bloc/word_search_bloc.dart';
import 'package:grid_wars/feature/x_and_o/presentation/blocs/x_and_o_bloc/x_o_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageRepository.getInstance();
  });

  test('Minesweeper rewards reveal exact counts without changing flags or mines', () async {
    final b = MinesweeperBloc(random: Random(37));
    addTearDown(b.close);
    await b.stream.first;
    expect(b.bonusLimit, 0);
    b.add(const RevealCell$MinesweeperEvent(row: 0, col: 0));
    await b.stream.first;
    final first = b.state.board;
    final (r, c) = [
      for (final (r, row) in first.indexed)
        for (final (c, cell) in row.indexed)
          if (!cell.isMine && !cell.isRevealed) (r, c),
    ].first;
    b.add(ToggleFlag$MinesweeperEvent(row: r, col: c));
    await b.stream.first;
    for (final n in [1, 3]) {
      final before = b.state.board.expand((row) => row).where((cell) => cell.isRevealed).length;
      b.grantBonus(n);
      final board = (await b.stream.first).board;
      expect(board[r][c].isFlagged, isTrue);
      expect(board[r][c].isRevealed, isFalse);
      final shown = board.expand((row) => row).where((cell) => cell.isRevealed);
      expect(shown.length, before + n);
      expect(shown.any((cell) => cell.isMine), isFalse);
    }
  });

  test('2048 preserves the score and at least one tile', () async {
    final b = Game2048Bloc(random: Random(5));
    addTearDown(b.close);
    final original = await b.stream.first;
    final largest = original.board.expand((r) => r).reduce(max);
    expect(b.bonusLimit, 1);
    b.grantBonus(1);
    final updated = await b.stream.first;
    expect(updated.board.expand((r) => r).where((v) => v > 0), [largest]);
    expect(updated.score, original.score);
    expect(b.bonusLimit, 0);
  });

  test('Undo restores a real slide and consumes its history', () async {
    final b = Puzzle15Bloc(random: Random(11));
    addTearDown(b.close);
    final start = await b.stream.first;
    final blank = start.tiles.indexOf(0);
    b.add(TapTile$Puzzle15Event(index: blank % start.size == 0 ? blank + 1 : blank - 1));
    await b.stream.first;
    b.grantBonus(1);
    expect(await b.stream.first, start);
    expect(b.bonusLimit, 0);
  });

  test('Tic Tac Toe undoes two turns only once', () async {
    final b = XOBloc();
    addTearDown(b.close);
    final start = b.state;
    for (final i in [0, 4]) {
      b.add(TabEvent(index: i));
      await b.stream.first;
    }
    b.grantBonus(2);
    expect(await b.stream.first, start);
    expect(b.bonusLimit, 0);
  });

  test('Chess restores the moving side, original board and last move', () async {
    final b = ChessBloc();
    addTearDown(b.close);
    final start = b.state;
    for (final row in [6, 4]) {
      b.add(SelectSquare$ChessEvent(row: row, col: 4));
      await b.stream.first;
    }
    b.grantBonus(1);
    final result = await b.stream.first;
    expect(result.board, start.board);
    expect(result.turn, start.turn);
    expect(result.lastMove, isNull);
    expect(result.selected, isNull);
  });

  test('Mental pauses the clock and caps extra time', () async {
    final b = MentalBloc();
    addTearDown(b.close);
    await b.stream.first;
    b.panelOpen = true;
    b.add(const StartTimer$MentalEvent());
    b.grantBonus(15);
    expect((await b.stream.first).timer, 25);
    expect(b.bonusLimit, 0);
  });

  test('Nard awards the best of four pairs but consumes one turn', () async {
    final random = Random(36);
    int die() => random.nextInt(6) + 1;
    final best = List.generate(4, (_) => die() + die()).reduce(max);
    final b = NardBloc(random: Random(36));
    addTearDown(b.close);
    b.grantBonus(4);
    final state = await b.stream.first;
    expect(state.player1Score, best);
    expect(state.currentPlayer, 2);
    expect(state.player2Score, 0);
  });

  test('Word Search reveals two matching paths and clears selection', () async {
    final b = WordSearchBloc(random: Random(42));
    addTearDown(b.close);
    await b.stream.first;
    b.grantBonus(2);
    final state = await b.stream.first;
    expect(state.foundWords.length, 2);
    expect(state.foundCells, isNotEmpty);
    expect(state.selection, isEmpty);
  });

  test('Hangman helps without adding wrong guesses', () async {
    final b = HangmanBloc(random: Random(9));
    addTearDown(b.close);
    await b.stream.first;
    b.grantBonus(2);
    final state = await b.stream.first;
    expect(state.guessedLetters.length, 2);
    expect(state.wrongGuessCount, 0);
  });

  test('Slow motion expires mid-frame and resets on replay', () {
    final clock = HalfSpeed()..start(10);
    addTearDown(clock.dispose);
    expect(clock.advance(9), 4.5);
    expect(clock.value, 1);
    expect(clock.advance(2), 1.5);
    expect(clock.value, 0);
    clock.start(30);
    clock.start(0);
    expect(clock.advance(1), 1);
  });

  test('Bubble removal gives no score and cannot overdraw', () {
    final engine = BubbleShooterEngine(random: Random(9));
    final start = engine.bubbleCount;
    engine.clearLowest(start + 1);
    expect(engine.bubbleCount, start);
    engine.clearLowest(6);
    expect(engine.bubbleCount, lessThanOrEqualTo(start - 6));
    expect(engine.score, 0);
  });
}
