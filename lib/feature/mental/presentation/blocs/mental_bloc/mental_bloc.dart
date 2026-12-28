import 'dart:async';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/feature/daily_challenge/domain/services/daily_challenge_service.dart';
import 'package:grid_wars/feature/game_stats/domain/services/game_stats_service.dart';
import 'package:grid_wars/feature/mental/domain/entities/answer.dart';
import 'package:grid_wars/feature/mental/domain/entities/mental_question.dart';

part 'mental_event.dart';
part 'mental_questions.dart';
part 'mental_state.dart';

class MentalBloc extends Bloc<MentalEvent, MentalState> {
  MentalBloc() : super(MentalState()) {
    on<MentalEvent>(
      (event, emit) => switch (event) {
        _Bonus _ => _bonus(event, emit),
        InitialData$MentalEvent _ => _initialData(event, emit),
        StartTimer$MentalEvent _ => _startTimer(event, emit),
        SelectAnswer$MentalEvent _ => _selectAnswer(event, emit),
        UpdateQuestions$MentalEvent _ => _updateQuestions(event, emit),
        GameOver$MentalEvent _ => _gameOver(event, emit),
        RestartGame$MentalEvent _ => _restartGame(event, emit),
      },
    );

    add(const InitialData$MentalEvent());
  }

  Timer? _timer;
  final _random = Random();

  void _initialData(InitialData$MentalEvent event, Emitter<MentalState> emit) {
    _stopTimer();
    List<MentalQuestion> questions = List.generate(10, (_) => _generateMathQuestion());

    emit(
      state.copyWith(currentQuestionIndex: 0, correctAnswerCount: 0, questions: questions, timer: 10, timeBudget: 10),
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (panelOpen || isClosed || state.isGameOver) return;
      if (state.timer > 0) {
        add(const StartTimer$MentalEvent());
      } else {
        add(const GameOver$MentalEvent());
      }
    });
  }

  void _startTimer(StartTimer$MentalEvent event, Emitter<MentalState> emit) {
    if (!panelOpen && !state.isGameOver && state.timer > 0) emit(state.copyWith(timer: state.timer - 1));
  }

  void _selectAnswer(SelectAnswer$MentalEvent event, Emitter<MentalState> emit) {
    if (state.isGameOver || state.isResult) return;
    if (state.questions[state.currentQuestionIndex].answers[event.answerIndex].isCorrect) {
      if ((state.currentQuestionIndex + 2) % 10 == 0) add(const UpdateQuestions$MentalEvent());

      emit(
        state.copyWith(
          correctAnswerCount: state.correctAnswerCount + 1,
          currentQuestionIndex: state.currentQuestionIndex + 1,
          timer: 10,
          timeBudget: 10,
        ),
      );
    } else {
      Answer answer = state.questions[state.currentQuestionIndex].answers[event.answerIndex];
      state.questions[state.currentQuestionIndex].answers[event.answerIndex] = answer.copyWith(isSelected: true);

      add(const GameOver$MentalEvent());
    }
  }

  void _updateQuestions(UpdateQuestions$MentalEvent event, Emitter<MentalState> emit) {
    List<MentalQuestion> questions = List.generate(
      10,
      (_) => _generateMathQuestion(state.rangeMaxNumber, state.rangeMaxNumber + 10),
    );

    emit(state.copyWith(questions: [...state.questions, ...questions], rangeMaxNumber: state.rangeMaxNumber + 10));
  }

  Future<void> _gameOver(GameOver$MentalEvent event, Emitter<MentalState> emit) async {
    if (state.isGameOver) return;
    if (state.correctAnswerCount >= 10) {
      unawaited(DailyChallengeService.notifyGameCompleted('math'));
    }
    unawaited(GameStatsService.recordCompletion('math', value: state.correctAnswerCount));

    emit(state.copyWith(isGameOver: true));

    _stopTimer();

    await Future.delayed(Duration(seconds: 2));

    if (isClosed || emit.isDone || !state.isGameOver) return;
    emit(state.copyWith(isResult: true));
  }

  void _restartGame(RestartGame$MentalEvent event, Emitter<MentalState> emit) {
    emit(state.copyWith(isGameOver: false, isResult: false));

    add(const InitialData$MentalEvent());
  }

  void _stopTimer() {
    if (_timer != null) {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  Future<void> close() {
    // The periodic timer started in _initialData otherwise keeps firing
    // after the bloc is disposed (e.g. navigating away mid-game, before a
    // game-over ever cancels it) and calls add() on a closed bloc forever.
    _stopTimer();
    return super.close();
  }

  bool panelOpen = false;

  int get bonusLimit => state.isGameOver || state.questions.isEmpty || state.timer <= 0 ? 0 : 25 - state.timer;
  void grantBonus(int count) => add(_Bonus(count, state));

  void _bonus(_Bonus event, Emitter<MentalState> emit) {
    final count = event.count;
    if (!identical(event.snapshot, state) || count <= 0 || count > bonusLimit) return;
    emit(state.copyWith(timer: state.timer + count, timeBudget: state.timer + count));
  }
}
