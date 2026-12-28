part of 'sudoku_bloc.dart';

class SudokuState extends Equatable {
  final SudokuDifficulty difficulty;
  final List<List<int>> givens;
  final List<List<int>> solution;
  final List<List<int>> board;
  final int? selectedRow;
  final int? selectedCol;
  final int mistakes;
  final bool isSolved;
  final bool soundEnabled;
  final int rewardsReceived;

  const SudokuState({
    this.difficulty = SudokuDifficulty.easy,
    this.givens = const [],
    this.solution = const [],
    this.board = const [],
    this.selectedRow,
    this.selectedCol,
    this.mistakes = 0,
    this.isSolved = false,
    this.soundEnabled = true,
    this.rewardsReceived = 0,
  });

  bool isGiven(int row, int col) => givens[row][col] != 0;

  bool hasError(int row, int col) {
    final value = board[row][col];
    return value != 0 && value != solution[row][col];
  }

  int get wrongNumbers => board.indexed.fold(0, (count, row) => count + row.$2.indexed.where((cell) => hasError(row.$1, cell.$1)).length);

  SudokuState copyWith({
    SudokuDifficulty? difficulty,
    List<List<int>>? givens,
    List<List<int>>? solution,
    List<List<int>>? board,
    int? selectedRow,
    int? selectedCol,
    bool clearSelection = false,
    int? mistakes,
    bool? isSolved,
    bool? soundEnabled,
    int? rewardsReceived,
  }) {
    return SudokuState(
      difficulty: difficulty ?? this.difficulty,
      givens: givens ?? this.givens,
      solution: solution ?? this.solution,
      board: board ?? this.board,
      selectedRow: clearSelection ? null : (selectedRow ?? this.selectedRow),
      selectedCol: clearSelection ? null : (selectedCol ?? this.selectedCol),
      mistakes: mistakes ?? this.mistakes,
      isSolved: isSolved ?? this.isSolved,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      rewardsReceived: rewardsReceived ?? this.rewardsReceived,
    );
  }

  @override
  List<Object?> get props => [
    difficulty,
    givens,
    solution,
    board,
    selectedRow,
    selectedCol,
    mistakes,
    isSolved,
    soundEnabled,
    rewardsReceived,
  ];
}
