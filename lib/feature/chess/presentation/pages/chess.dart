import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/constants/game_accent_colors.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/core/widgets/buttons/animated_button.dart';
import 'package:grid_wars/feature/chess/domain/entities/chess_piece.dart';
import 'package:grid_wars/feature/chess/domain/services/chess_rules.dart';
import 'package:grid_wars/feature/chess/presentation/blocs/chess_bloc/chess_bloc.dart';

const Map<PieceType, String> _whiteGlyphs = {
  PieceType.king: '♔',
  PieceType.queen: '♕',
  PieceType.rook: '♖',
  PieceType.bishop: '♗',
  PieceType.knight: '♘',
  PieceType.pawn: '♙',
};
const Map<PieceType, String> _blackGlyphs = {
  PieceType.king: '♚',
  PieceType.queen: '♛',
  PieceType.rook: '♜',
  PieceType.bishop: '♝',
  PieceType.knight: '♞',
  PieceType.pawn: '♟',
};

String _glyphFor(ChessPiece piece) => (piece.color == PieceColor.white ? _whiteGlyphs : _blackGlyphs)[piece.type]!;

class Chess extends StatelessWidget {
  const Chess({super.key});

  @override
  Widget build(BuildContext context) {
    final Color accent = gameAccentColor(HomeScreenApps.chess);

    final session = context.read<ChessBloc>();
    return GameScene(
      actions: [
        GameTools(
          game: HomeScreenApps.chess,
          session: session,
          limit: () => session.bonusLimit,
          grant: session.grantBonus,
          large: 2,
          options: () => BlocBuilder<ChessBloc, ChessState>(
            bloc: session,
            builder: (_, state) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: GameMode.values.map((mode) {
                    final bool isSelected = state.mode == mode;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: AnimatedButton(
                        onTap: () => context.read<ChessBloc>().add(SelectMode$ChessEvent(mode: mode)),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: GamePalette.forGame(HomeScreenApps.chess).tile(
                            color: isSelected
                                ? GamePalette.forGame(HomeScreenApps.chess).accent.withValues(alpha: 0.2)
                                : Colors.white.withValues(alpha: 0.05),
                            border: Border.all(
                              color: isSelected ? GamePalette.forGame(HomeScreenApps.chess).accent : Colors.white24,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            mode == GameMode.friend ? 'xoUi.friend'.tr() : 'xoUi.bot'.tr(),
                            style: TextStyle(
                              color: isSelected ? GamePalette.forGame(HomeScreenApps.chess).accent : Colors.white70,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (state.mode == GameMode.bot) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: BotDifficulty.values.map((difficulty) {
                      final bool isSelected = state.botDifficulty == difficulty;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: AnimatedButton(
                          onTap: () =>
                              context.read<ChessBloc>().add(SelectDifficulty$ChessEvent(difficulty: difficulty)),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: GamePalette.forGame(HomeScreenApps.chess).tile(
                              color: isSelected ? accent.withValues(alpha: 0.25) : Colors.white.withValues(alpha: 0.05),
                              border: Border.all(color: isSelected ? accent : Colors.white24),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'gameUi.${difficulty.name}'.tr(),
                              style: TextStyle(
                                color: isSelected ? accent : Colors.white70,
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
      naturalBody: true,
      game: HomeScreenApps.chess,
      minBodyHeight: 440,
      body: BlocConsumer<ChessBloc, ChessState>(
        listenWhen: (previous, current) => !previous.isGameOver && current.isGameOver,
        listener: (context, state) {
          final bloc = context.read<ChessBloc>();
          final String title = state.isCheckmate
              ? (state.winner == PieceColor.white ? 'WHITE WINS' : 'BLACK WINS')
              : 'STALEMATE';
          showDialog(
            context: context,
            useRootNavigator: false,
            barrierDismissible: false,
            builder: (_) => BlocProvider.value(
              value: bloc,
              child: _ResultDialog(title: title),
            ),
          );
        },
        builder: (context, state) {
          return Column(
            children: [
              const SizedBox(height: 8),
              const SizedBox(height: 10),
              _StatusBar(state: state),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AspectRatio(aspectRatio: 1, child: _ChessBoard(state: state)),
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
      footer: GameAction(
        game: HomeScreenApps.chess,
        label: LocaleKeys.resetGame.tr(),
        onTap: () => context.read<ChessBloc>().add(const ResetGame$ChessEvent()),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.state});

  final ChessState state;

  @override
  Widget build(BuildContext context) {
    final bool botIsBlack = state.mode == GameMode.bot;
    String label() {
      if (state.turn == PieceColor.white) return 'WHITE TO MOVE';
      return botIsBlack ? 'BOT THINKING…' : 'BLACK TO MOVE';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: GamePalette.forGame(HomeScreenApps.chess).tile(
        color: Colors.white.withValues(alpha: 0.06),
        border: Border.all(color: Colors.white24),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        state.isCheck ? '${label()} — CHECK!' : label(),
        style: TextStyle(
          color: state.isCheck ? Colors.redAccent : Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _ChessBoard extends StatelessWidget {
  const _ChessBoard({required this.state});

  final ChessState state;

  @override
  Widget build(BuildContext context) {
    final Set<(int, int)> legalTargets = {for (final m in state.legalMoves) (m.toRow, m.toCol)};
    final (int, int)? checkedKing = state.isCheck ? ChessRules.findKing(state.board, state.turn) : null;

    return Container(
      decoration: GamePalette.forGame(HomeScreenApps.chess).tile(
        border: Border.all(color: Colors.white24),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: GridView.builder(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 64,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 8),
        itemBuilder: (context, index) {
          final int row = index ~/ 8;
          final int col = index % 8;
          final piece = state.board[row][col];
          final bool isDark = (row + col).isOdd;
          final bool isSelected = state.selected == (row, col);
          final bool isLegalTarget = legalTargets.contains((row, col));
          final move = state.lastMove;
          final bool isLastMoveSquare =
              move != null &&
              ((move.fromRow == row && move.fromCol == col) || (move.toRow == row && move.toCol == col));
          final bool isCheckedKingSquare = checkedKing == (row, col);

          Color bg = isDark ? const Color(0xFF4E342E) : const Color(0xFFEFEBE0);
          if (isCheckedKingSquare) {
            bg = const Color(0xFFD32F2F);
          } else if (isSelected) {
            bg = const Color(0xFF64B5F6);
          } else if (isLastMoveSquare) {
            bg = Color.alphaBlend(const Color(0x552196F3), bg);
          }

          return GestureDetector(
            onTap: () => context.read<ChessBloc>().add(SelectSquare$ChessEvent(row: row, col: col)),
            child: Container(
              decoration: GamePalette.forGame(HomeScreenApps.chess).tile(color: bg, borderRadius: BorderRadius.zero),
              alignment: Alignment.center,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (piece != null)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Text(
                          _glyphFor(piece),
                          style: TextStyle(
                            fontSize: 30,
                            shadows: const [
                              Shadow(color: Color(0x99613D25), offset: Offset(1, 2), blurRadius: 2),
                              Shadow(color: Colors.white38, offset: Offset(-1, -1)),
                            ],
                            color: piece.color == PieceColor.white ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  if (isLegalTarget && piece == null)
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.5)),
                    ),
                  if (isLegalTarget && piece != null)
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.redAccent, width: 2.5),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ResultDialog extends StatelessWidget {
  const _ResultDialog({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return GameResultDialog(
      game: HomeScreenApps.chess,
      title: title,
      details: [],
      onReplay: () {
        Navigator.of(context).pop();
        context.read<ChessBloc>().add(const ResetGame$ChessEvent());
      },
    );
  }
}
