import 'package:grid_wars/core/constants/app_icons.dart';

enum HomeScreenApps {
  farmstead(icon: AppIcons.farmstead, name: "Farmstead", rating: 5, isActive: true, hasRewardedBonus: true),
  mario2D(icon: AppIcons.game, name: "Super Platformer", rating: 5, isActive: true),
  ticTacToe(icon: AppIcons.ticTac, name: "Tic Tac Toe", rating: 5, isActive: true),
  fifteenPuzzle(icon: AppIcons.game, name: "15 Puzzle", rating: 4, isActive: true),
  chess(icon: AppIcons.chessRook, name: "Chess", rating: 5, isActive: true),
  sudoku(icon: AppIcons.sudoku, name: "Sudoku", rating: 3, isActive: true, hasRewardedBonus: true),
  math(icon: AppIcons.plusEqual, name: "Mental", rating: 5, isActive: true),
  nard(icon: AppIcons.dice5, name: "Nard", rating: 3, isActive: true),
  wordSearch(icon: AppIcons.language, name: "Word Search", rating: 4, isActive: true),
  game2048(icon: AppIcons.game, name: "2048", rating: 4, isActive: true),
  minesweeper(icon: AppIcons.game, name: "Minesweeper", rating: 4, isActive: true),
  oceanSweep(icon: AppIcons.game, name: "Ocean Sweep", rating: 4, isActive: false),
  snake(icon: AppIcons.game, name: "Snake", rating: 4, isActive: true),
  hangman(icon: AppIcons.language, name: "Hangman", rating: 4, isActive: true),
  tetris(icon: AppIcons.game, name: "Tetris", rating: 5, isActive: true),
  bubbleShooter(icon: AppIcons.game, name: "Bubble Shooter", rating: 4, isActive: true);

  const HomeScreenApps({
    required this.icon,
    required this.name,
    required this.rating,
    required this.isActive,
    this.hasRewardedBonus = false,
  });

  final String icon;
  final String name;
  final int rating;
  final bool isActive;

  /// Optional earned-reward placement, not an automatic ad or paid game.
  final bool hasRewardedBonus;

  /// Full-color library art; small SVGs remain for monochrome interface symbols.
  String get artwork => switch (this) {
    farmstead => 'assets/images/game_cards/farmstead.webp',
    mario2D => 'assets/images/game_cards/mario2D.webp',
    ticTacToe => 'assets/images/game_cards/ticTacToe.webp',
    fifteenPuzzle => 'assets/images/game_cards/fifteenPuzzle.webp',
    chess => 'assets/images/game_cards/chess.webp',
    sudoku => 'assets/images/game_cards/sudoku.webp',
    math => 'assets/images/game_cards/math.webp',
    nard => 'assets/images/game_cards/nard.webp',
    wordSearch => 'assets/images/game_cards/wordSearch.webp',
    game2048 => 'assets/images/game_cards/game2048.webp',
    minesweeper => 'assets/images/game_cards/minesweeper.webp',
    oceanSweep => 'assets/images/game_cards/oceanSweep.webp',
    snake => 'assets/images/game_cards/snake.webp',
    hangman => 'assets/images/game_cards/hangman.webp',
    tetris => 'assets/images/game_cards/tetris.webp',
    bubbleShooter => 'assets/images/game_cards/bubbleShooter.webp',
  };

  bool get isMario2D => this == HomeScreenApps.mario2D;

  bool get isTicTacToe => this == HomeScreenApps.ticTacToe;

  bool get isFifteenPuzzle => this == HomeScreenApps.fifteenPuzzle;

  bool get isChess => this == HomeScreenApps.chess;

  bool get isSudoku => this == HomeScreenApps.sudoku;

  bool get isMath => this == HomeScreenApps.math;

  bool get isNard => this == HomeScreenApps.nard;

  bool get isWordSearch => this == HomeScreenApps.wordSearch;

  bool get isGame2048 => this == HomeScreenApps.game2048;

  bool get isMinesweeper => this == HomeScreenApps.minesweeper;

  bool get isOceanSweep => this == HomeScreenApps.oceanSweep;

  bool get isSnake => this == HomeScreenApps.snake;

  bool get isHangman => this == HomeScreenApps.hangman;

  bool get isTetris => this == HomeScreenApps.tetris;

  bool get isBubbleShooter => this == HomeScreenApps.bubbleShooter;

  static HomeScreenApps fromString(String value) {
    return HomeScreenApps.values.firstWhere((element) => element.name == value, orElse: () => HomeScreenApps.chess);
  }
}
