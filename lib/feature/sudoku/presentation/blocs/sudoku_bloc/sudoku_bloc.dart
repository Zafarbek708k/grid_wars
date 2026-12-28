import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/feature/daily_challenge/domain/services/daily_challenge_service.dart';
import 'package:grid_wars/feature/game_stats/domain/services/game_stats_service.dart';
import 'package:grid_wars/feature/sudoku/domain/entities/sudoku_difficulty.dart';
import 'package:grid_wars/feature/sudoku/domain/services/sudoku_generator.dart';
import 'package:grid_wars/feature/sudoku/domain/services/sudoku_preferences.dart';
import 'package:grid_wars/feature/sudoku/domain/entities/sudoku_bonus.dart';

part 'sudoku_event.dart';
part 'sudoku_state.dart';

class SudokuBloc extends Bloc<SudokuEvent, SudokuState> {
  SudokuBloc() : super(SudokuState(soundEnabled: SudokuPreferences.soundEnabled)) {
    on<NewGame$SudokuEvent>(_newGame);
    on<SelectCell$SudokuEvent>(_selectCell);
    on<InputNumber$SudokuEvent>(_inputNumber);
    on<Erase$SudokuEvent>(_erase);
    on<ResetGame$SudokuEvent>(_resetGame);
    on<RewardedHint$SudokuEvent>(_rewardedHint);
    on<RewardedBonus$SudokuEvent>(_rewardedBonus);
    on<SetSound$SudokuEvent>((event, emit) {
      emit(state.copyWith(soundEnabled: event.enabled));
      unawaited(SudokuPreferences.saveSound(event.enabled));
    });

    add(NewGame$SudokuEvent(difficulty: SudokuPreferences.difficulty));
  }

  int _roundRevision = 0;
  int get roundRevision => _roundRevision;
  final _claimedRewards = <Object>{};

  bool canReceiveAdHint(int revision) =>
      !isClosed && revision == _roundRevision && state.board.isNotEmpty && !state.isSolved;

  bool canReceiveAdBonus(int revision, SudokuBonus bonus) {
    if (!canReceiveAdHint(revision)) return false;
    return switch (bonus) {
      SudokuBonus.revealCell => true,
      SudokuBonus.revealThree =>
        state.board.indexed.fold<int>(
              0,
              (n, row) => n + row.$2.indexed.where((cell) => cell.$2 != state.solution[row.$1][cell.$1]).length,
            ) >=
            3,
      SudokuBonus.clearWrongNumbers => state.wrongNumbers > 0,
      SudokuBonus.resetMistakes => state.mistakes > 0,
    };
  }

  void _rewardedBonus(RewardedBonus$SudokuEvent event, Emitter<SudokuState> emit) {
    if (!canReceiveAdBonus(event.revision, event.bonus) || !_claimedRewards.add(event.claimToken)) {
      return;
    }
    switch (event.bonus) {
      case SudokuBonus.revealCell:
        _rewardedHint(RewardedHint$SudokuEvent(revision: event.revision), emit);
      case SudokuBonus.revealThree:
        _rewardedHint(RewardedHint$SudokuEvent(revision: event.revision), emit, count: 3);
      case SudokuBonus.clearWrongNumbers:
        final board = state.board.indexed
            .map((row) => row.$2.indexed.map((cell) => state.hasError(row.$1, cell.$1) ? 0 : cell.$2).toList())
            .toList();
        emit(state.copyWith(board: board, rewardsReceived: state.rewardsReceived + 1));
      case SudokuBonus.resetMistakes:
        emit(state.copyWith(mistakes: 0, rewardsReceived: state.rewardsReceived + 1));
    }
  }

  void _rewardedHint(RewardedHint$SudokuEvent event, Emitter<SudokuState> emit, {int count = 1}) {
    if (!canReceiveAdHint(event.revision)) return;
    final board = state.board.map((row) => List<int>.from(row)).toList();
    var row = state.selectedRow, col = state.selectedCol;
    if (row == null || col == null || state.isGiven(row, col) || board[row][col] == state.solution[row][col]) {
      final target = [
        for (var r = 0; r < 9; r++)
          for (var c = 0; c < 9; c++)
            if (board[r][c] != state.solution[r][c]) (r, c),
      ].firstOrNull;
      if (target == null) return;
      (row, col) = target;
    }
    board[row][col] = state.solution[row][col];
    if (count > 1) {
      for (var r = 0; r < 9 && count > 1; r++) {
        for (var c = 0; c < 9 && count > 1; c++) {
          if (board[r][c] == state.solution[r][c]) continue;
          board[r][c] = state.solution[r][c];
          count--;
        }
      }
    }
    final solved = board.indexed.every((r) => r.$2.indexed.every((c) => c.$2 == state.solution[r.$1][c.$1]));
    if (solved) {
      unawaited(DailyChallengeService.notifyGameCompleted('sudoku'));
      unawaited(GameStatsService.recordCompletion('sudoku', value: state.mistakes, lowerIsBetter: true));
    }
    emit(
      state.copyWith(
        board: board,
        selectedRow: row,
        selectedCol: col,
        isSolved: solved,
        rewardsReceived: state.rewardsReceived + 1,
      ),
    );
  }

  FutureOr<void> _newGame(NewGame$SudokuEvent event, Emitter<SudokuState> emit) {
    _roundRevision++;
    _claimedRewards.clear();
    unawaited(SudokuPreferences.saveDifficulty(event.difficulty));
    final puzzle = SudokuGenerator.generatePuzzle(event.difficulty);
    emit(
      SudokuState(
        difficulty: event.difficulty,
        soundEnabled: state.soundEnabled,
        givens: puzzle.givens,
        solution: puzzle.solution,
        board: puzzle.givens.map((row) => List<int>.from(row)).toList(),
      ),
    );
  }

  FutureOr<void> _resetGame(ResetGame$SudokuEvent event, Emitter<SudokuState> emit) {
    _roundRevision++;
    _claimedRewards.clear();
    emit(
      state.copyWith(
        board: state.givens.map((row) => List<int>.from(row)).toList(),
        clearSelection: true,
        mistakes: 0,
        isSolved: false,
        rewardsReceived: 0,
      ),
    );
  }

  FutureOr<void> _selectCell(SelectCell$SudokuEvent event, Emitter<SudokuState> emit) {
    if (state.isSolved ||
        event.row < 0 ||
        event.row >= 9 ||
        event.col < 0 ||
        event.col >= 9 ||
        state.board.isEmpty ||
        state.isGiven(event.row, event.col)) {
      return null;
    }
    emit(state.copyWith(selectedRow: event.row, selectedCol: event.col));
  }

  FutureOr<void> _inputNumber(InputNumber$SudokuEvent event, Emitter<SudokuState> emit) {
    if (state.isSolved || event.value < 1 || event.value > 9) return null;
    final row = state.selectedRow;
    final col = state.selectedCol;
    if (row == null || col == null || state.isGiven(row, col)) return null;
    if (state.board[row][col] == event.value) return null;

    final List<List<int>> newBoard = state.board.map((r) => List<int>.from(r)).toList();
    newBoard[row][col] = event.value;

    final bool isCorrectNow = event.value == state.solution[row][col];
    final int mistakes = isCorrectNow ? state.mistakes : state.mistakes + 1;

    final bool solved = newBoard.indexed.every(
      (rowEntry) => rowEntry.$2.indexed.every((colEntry) => colEntry.$2 == state.solution[rowEntry.$1][colEntry.$1]),
    );
    if (solved) {
      unawaited(DailyChallengeService.notifyGameCompleted('sudoku'));
      unawaited(GameStatsService.recordCompletion('sudoku', value: mistakes, lowerIsBetter: true));
    }

    emit(state.copyWith(board: newBoard, mistakes: mistakes, isSolved: solved));
  }

  FutureOr<void> _erase(Erase$SudokuEvent event, Emitter<SudokuState> emit) {
    if (state.isSolved) return null;
    final row = state.selectedRow;
    final col = state.selectedCol;
    if (row == null || col == null || state.isGiven(row, col)) return null;
    if (state.board[row][col] == 0) return null;

    final List<List<int>> newBoard = state.board.map((r) => List<int>.from(r)).toList();
    newBoard[row][col] = 0;
    emit(state.copyWith(board: newBoard));
  }
}
