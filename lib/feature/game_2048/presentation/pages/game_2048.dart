import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grid_wars/core/constants/locale_keys.dart';
import 'package:grid_wars/core/widgets/buttons/clay_button.dart';
import '../blocs/game2048_bloc/game2048_bloc.dart';
import '../widgets/game2048_board.dart';
import '../widgets/game2048_result_dialog.dart';
import '../widgets/game2048_style.dart';

class Game2048 extends StatelessWidget {
  const Game2048({super.key});

  void _result(BuildContext context, Game2048State state) {
    final bloc = context.read<Game2048Bloc>();
    final pageNavigator = Navigator.of(context);
    showDialog<void>(
      context: context,
      useRootNavigator: false,
      barrierDismissible: false,
      builder: (dialogContext) => Game2048ResultDialog(
        won: state.hasWon && !state.isGameOver,
        score: state.score,
        best: state.best,
        onReplay: () {
          Navigator.of(dialogContext).pop();
          if (!bloc.isClosed) bloc.add(const NewGame$Game2048Event());
        },
        onHome: () {
          Navigator.of(dialogContext).pop();
          pageNavigator.pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF241D27),
    body: Game2048Background(
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Row(
                children: [
                  SizedBox(
                    width: 52,
                    child: ClayBackButton(onTap: () => Navigator.of(context).pop(), color: const Color(0xFFB67B42)),
                  ),
                  const Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '2048',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFFFE8BB),
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 52),
                ],
              ),
            ),
            Expanded(
              child: BlocConsumer<Game2048Bloc, Game2048State>(
                listenWhen: (previous, current) =>
                    (!previous.hasWon && current.hasWon) || (!previous.isGameOver && current.isGameOver),
                listener: _result,
                builder: (context, state) {
                  if (state.board.isEmpty) return const SizedBox.shrink();
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 650 && constraints.maxWidth > constraints.maxHeight;
                      final maxWidth = math.min(constraints.maxWidth - 32, wide ? 880.0 : 440.0);
                      final details = _details(context, state, wide);
                      final board = Game2048Board(
                        board: state.board,
                        onMove: (direction) =>
                            context.read<Game2048Bloc>().add(Move$Game2048Event(direction: direction)),
                      );
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: maxWidth),
                            child: wide
                                ? Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Expanded(child: details),
                                      const SizedBox(width: 28),
                                      SizedBox(
                                        width: math.min(maxWidth * .52, math.max(190, constraints.maxHeight - 40)),
                                        child: board,
                                      ),
                                    ],
                                  )
                                : Column(
                                    children: [
                                      details,
                                      const SizedBox(height: 24),
                                      board,
                                      const SizedBox(height: 18),
                                      _hint(),
                                      const SizedBox(height: 20),
                                      _reset(context),
                                    ],
                                  ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _details(BuildContext context, Game2048State state, bool wide) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        children: [
          Image.asset(
            'assets/images/game_cards/game2048.webp',
            width: 86,
            height: 86,
            cacheWidth: 256,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'game2048Ui.tagline'.tr(),
                  style: const TextStyle(color: game2048Gold, fontSize: 18, fontWeight: FontWeight.w900, height: 1.3),
                ),
                const SizedBox(height: 6),
                Text(
                  'game2048Ui.subtitle'.tr(),
                  style: const TextStyle(color: Color(0xFFD2B79D), fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 15),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Game2048Stat(label: LocaleKeys.score.tr(), value: state.score),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Game2048Stat(label: 'game2048Ui.best'.tr(), value: state.best, best: true),
          ),
        ],
      ),
      if (wide) ...[const SizedBox(height: 24), _hint(), const SizedBox(height: 20), _reset(context)],
    ],
  );

  Widget _hint() => Text(
    'game2048Ui.hint'.tr(),
    textAlign: TextAlign.center,
    style: const TextStyle(color: Color(0xFFC9AF96), fontSize: 12, height: 1.5),
  );

  Widget _reset(BuildContext context) => Game2048Action(
    label: LocaleKeys.resetGame.tr(),
    icon: Icons.refresh_rounded,
    onTap: () => context.read<Game2048Bloc>().add(const NewGame$Game2048Event()),
  );
}
