part of 'mental_bloc.dart';

class MentalState extends Equatable {
  const MentalState({
    this.correctAnswerCount = 0,
    this.timer = 10,
    this.timeBudget = 10,
    this.questions = const [],
    this.currentQuestionIndex = -1,
    this.isGameOver = false,
    this.rangeMaxNumber = 10,
    this.isResult = false,
  });

  final int correctAnswerCount;
  final int timer, timeBudget;
  final List<MentalQuestion> questions;
  final int currentQuestionIndex;
  final bool isGameOver;
  final int rangeMaxNumber;
  final bool isResult;

  MentalState copyWith({
    int? correctAnswerCount,
    int? timer,
    int? timeBudget,
    List<MentalQuestion>? questions,
    int? currentQuestionIndex,
    bool? isGameOver,
    int? rangeMaxNumber,
    bool? isResult,
  }) {
    return MentalState(
      correctAnswerCount: correctAnswerCount ?? this.correctAnswerCount,
      timer: timer ?? this.timer,
      timeBudget: timeBudget ?? this.timeBudget,
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      isGameOver: isGameOver ?? this.isGameOver,
      rangeMaxNumber: rangeMaxNumber ?? this.rangeMaxNumber,
      isResult: isResult ?? this.isResult,
    );
  }

  @override
  List<Object?> get props => [
    correctAnswerCount,
    timer,
    timeBudget,
    ...questions,
    currentQuestionIndex,
    isGameOver,
    rangeMaxNumber,
    isResult,
  ];
}
