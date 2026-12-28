import 'dart:async';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/enums/game_mode_enum.dart';
import 'package:grid_wars/feature/game_stats/domain/services/game_stats_service.dart';

export 'package:grid_wars/core/enums/game_mode_enum.dart';

part 'nard_event.dart';
part 'nard_state.dart';

/// A 2-player dice-count companion for Nard (backgammon) — no board or
/// pieces, just whose turn it is, the last roll, and each player's running
/// total. In bot mode, player 2 rolls automatically after a short delay.
class NardBloc extends Bloc<NardEvent, NardState> {
  NardBloc({Random? random}) : _random = random ?? Random(), super(const NardState()) {
    on<_Bonus>(_bonus);
    on<RollDice$NardEvent>(_rollDice);
    on<ResetGame$NardEvent>(_resetGame);
    on<SelectMode$NardEvent>(_selectMode);
    on<RequestBotRoll$NardEvent>(_requestBotRoll);
  }

  final Random _random;
  int _roundRevision = 0;

  FutureOr<void> _rollDice(RollDice$NardEvent event, Emitter<NardState> emit) {
    if (state.isBotTurn) return null; // human can't roll on the bot's behalf
    _performRoll(emit);
  }

  void _performRoll(Emitter<NardState> emit, {int attempts = 1}) {
    int dice1 = _random.nextInt(6) + 1;
    int dice2 = _random.nextInt(6) + 1;
    for (var i = 1; i < attempts; i++) {
      final a = _random.nextInt(6) + 1, b = _random.nextInt(6) + 1;
      if (a + b > dice1 + dice2) {
        dice1 = a;
        dice2 = b;
      }
    }
    final int total = dice1 + dice2;
    final int nextPlayer = state.currentPlayer == 1 ? 2 : 1;

    unawaited(GameStatsService.recordCompletion('nard'));

    emit(
      state.copyWith(
        dice1: dice1,
        dice2: dice2,
        hasRolled: true,
        player1Score: state.currentPlayer == 1 ? state.player1Score + total : state.player1Score,
        player2Score: state.currentPlayer == 2 ? state.player2Score + total : state.player2Score,
        currentPlayer: nextPlayer,
      ),
    );

    if (state.mode == GameMode.bot && nextPlayer == 2) {
      add(const RequestBotRoll$NardEvent());
    }
  }

  FutureOr<void> _requestBotRoll(RequestBotRoll$NardEvent event, Emitter<NardState> emit) async {
    final revision = _roundRevision;
    await Future.delayed(const Duration(milliseconds: 700));
    if (isClosed || emit.isDone || revision != _roundRevision) return;
    if (!state.isBotTurn) return;

    _performRoll(emit);
  }

  FutureOr<void> _selectMode(SelectMode$NardEvent event, Emitter<NardState> emit) {
    _roundRevision++;
    emit(NardState(mode: event.mode));
  }

  FutureOr<void> _resetGame(ResetGame$NardEvent event, Emitter<NardState> emit) {
    _roundRevision++;
    emit(NardState(mode: state.mode));
  }

  int get bonusLimit => state.isBotTurn ? 0 : 4;
  void grantBonus(int count) => add(_Bonus(count, state));

  void _bonus(_Bonus event, Emitter<NardState> emit) {
    final count = event.count;
    if (!identical(event.snapshot, state) || count <= 0 || count > bonusLimit) return;
    _performRoll(emit, attempts: count);
  }
}
