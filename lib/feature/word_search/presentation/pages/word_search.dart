import 'package:grid_wars/core/widgets/game_scene/game_scene.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/enums/home_screen_apps.dart';
import 'package:grid_wars/feature/word_search/presentation/blocs/word_search_bloc/word_search_bloc.dart';

class WordSearch extends StatelessWidget {
  const WordSearch({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<WordSearchBloc>();
    return GameScene(
      actions: [
        GameTools(
          game: HomeScreenApps.wordSearch,
          session: session,
          limit: () => session.bonusLimit,
          grant: session.grantBonus,
          large: 2,
          soundEvents: session.stream.map((s) => s.foundWords.length).distinct(),
        ),
      ],
      game: HomeScreenApps.wordSearch,
      minBodyHeight: 465,
      body: BlocConsumer<WordSearchBloc, WordSearchState>(
        listenWhen: (p, c) => !p.isSolved && c.isSolved,
        listener: (context, state) {
          if (state.isSolved) {
            final bloc = context.read<WordSearchBloc>();
            showDialog(
              context: context,
              useRootNavigator: false,
              barrierDismissible: false,
              builder: (_) => BlocProvider.value(value: bloc, child: const _WinDialog()),
            );
          }
        },
        builder: (context, state) {
          if (state.grid.isEmpty) return const SizedBox.shrink();

          final int size = state.grid.length;

          return Column(
            children: [
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 6,
                children: state.words.map((word) {
                  final bool found = state.foundWords.contains(word);
                  return Text(
                    word,
                    style: TextStyle(
                      color: found ? Colors.greenAccent : Colors.white70,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      decoration: found ? TextDecoration.lineThrough : TextDecoration.none,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final double cellSize = (constraints.maxWidth - 2) / size;

                          (int, int) cellAt(Offset localPosition) {
                            final int row = ((localPosition.dy - 1) / cellSize).floor().clamp(0, size - 1);
                            final int col = ((localPosition.dx - 1) / cellSize).floor().clamp(0, size - 1);
                            return (row, col);
                          }

                          return GestureDetector(
                            onPanStart: (details) {
                              final (row, col) = cellAt(details.localPosition);
                              context.read<WordSearchBloc>().add(StartSelection$WordSearchEvent(row: row, col: col));
                            },
                            onPanUpdate: (details) {
                              final (row, col) = cellAt(details.localPosition);
                              context.read<WordSearchBloc>().add(UpdateSelection$WordSearchEvent(row: row, col: col));
                            },
                            onPanEnd: (_) => context.read<WordSearchBloc>().add(const EndSelection$WordSearchEvent()),
                            child: Container(
                              decoration: GamePalette.forGame(HomeScreenApps.wordSearch).tile(
                                color: const Color(0xFF9E715A),
                                border: Border.all(color: Colors.white24),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: GridView.builder(
                                padding: EdgeInsets.zero,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: size * size,
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: size),
                                itemBuilder: (context, index) {
                                  final int row = index ~/ size;
                                  final int col = index % size;
                                  final bool isSelected = state.isSelected(row, col);
                                  final bool isFound = state.isFound(row, col);

                                  return Container(
                                    margin: const EdgeInsets.all(1),
                                    decoration: GamePalette.forGame(HomeScreenApps.wordSearch).tile(
                                      color: isSelected
                                          ? const Color(0xFFFFBA9E)
                                          : isFound
                                          ? const Color(0xFFD4E9B9)
                                          : const Color(0xFFFFEBCF),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    alignment: Alignment.center,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Padding(
                                        padding: const EdgeInsets.all(2),
                                        child: Text(
                                          state.grid[row][col],
                                          style: TextStyle(
                                            color: isFound ? const Color(0xFF31572E) : const Color(0xFF7C4B35),
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('gameUi.wordHint'.tr(), style: TextStyle(color: Colors.white38, fontSize: 12)),
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
      footer: GameAction(
        game: HomeScreenApps.wordSearch,
        label: LocaleKeys.resetGame.tr(),
        onTap: () => context.read<WordSearchBloc>().add(const NewGame$WordSearchEvent()),
      ),
    );
  }
}

class _WinDialog extends StatelessWidget {
  const _WinDialog();

  @override
  Widget build(BuildContext context) {
    return GameResultDialog(
      game: HomeScreenApps.wordSearch,
      title: LocaleKeys.youWin.tr(),
      details: [
        Text(
          'gameUi.wordsFound'.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70),
        ),
      ],
      onReplay: () {
        Navigator.of(context).pop();
        context.read<WordSearchBloc>().add(const NewGame$WordSearchEvent());
      },
    );
  }
}
